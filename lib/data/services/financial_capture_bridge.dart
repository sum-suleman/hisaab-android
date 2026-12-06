import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/transaction_source.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/services/pakistani_bank_parser.dart';
import '../providers/database_providers.dart';

class CapturePermissionStatus {
  const CapturePermissionStatus({
    required this.smsGranted,
    required this.notificationListenerEnabled,
  });

  final bool smsGranted;
  final bool notificationListenerEnabled;
}

final financialCaptureBridgeProvider = Provider<FinancialCaptureBridge>((ref) {
  final bridge = FinancialCaptureBridge(
    repository: ref.watch(transactionRepositoryProvider),
  );
  final isFlutterTest =
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
  if (!kIsWeb &&
      !isFlutterTest &&
      defaultTargetPlatform == TargetPlatform.android) {
    bridge.start();
  }
  ref.onDispose(bridge.dispose);
  return bridge;
});

/// Connects Android sender-restricted SMS & Notification channels to
/// [PakistaniBankParser] and Drift SQLite with FNV-1a deduplication.
class FinancialCaptureBridge {
  FinancialCaptureBridge({
    required this.repository,
    this.parser = const PakistaniBankParser(),
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  })  : _methodChannel =
            methodChannel ?? const MethodChannel('com.suleman.hisaab/capture'),
        _eventChannel = eventChannel ??
            const EventChannel('com.suleman.hisaab/capture_events');

  final TransactionRepository repository;
  final PakistaniBankParser parser;
  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  StreamSubscription<AppSettings>? _settingsSub;
  StreamSubscription<dynamic>? _eventsSub;
  AppSettings _latestSettings = const AppSettings();

  void start() {
    unawaited(
      repository.watchSettings().first.then((settings) {
        _latestSettings = settings;
        return syncAllowlists(settings);
      }).catchError((_) {}),
    );

    runZonedGuarded(() {
      _eventsSub ??= _eventChannel.receiveBroadcastStream().listen(
        (dynamic event) {
          if (event is Map) {
            unawaited(ingestRawEventMap(Map<String, dynamic>.from(event)));
          }
        },
        onError: (_) {},
      );
    }, (_, _) {});

    unawaited(drainQueuedEvents());
  }

  Future<void> syncAllowlists(AppSettings settings) async {
    try {
      await _methodChannel.invokeMethod<bool>('syncAllowlists', <String, dynamic>{
        'senders': settings.allowlistedSenders,
        'packages': settings.allowlistedPackages,
      });
    } on MissingPluginException {
      // No-op on Linux desktop / unit tests without Android channel binding.
    }
  }

  Future<int> drainQueuedEvents() async {
    try {
      final rawList =
          await _methodChannel.invokeListMethod<dynamic>('drainQueuedEvents');
      if (rawList == null || rawList.isEmpty) return 0;
      var inserted = 0;
      for (final item in rawList) {
        if (item is Map &&
            await ingestRawEventMap(Map<String, dynamic>.from(item))) {
          inserted++;
        }
      }
      return inserted;
    } on MissingPluginException {
      return 0;
    }
  }

  Future<CapturePermissionStatus> getPermissionStatus() async {
    try {
      final map = await _methodChannel
          .invokeMapMethod<String, dynamic>('getCapturePermissions');
      return CapturePermissionStatus(
        smsGranted: map?['smsGranted'] == true,
        notificationListenerEnabled:
            map?['notificationListenerEnabled'] == true,
      );
    } on MissingPluginException {
      return const CapturePermissionStatus(
        smsGranted: false,
        notificationListenerEnabled: false,
      );
    }
  }

  Future<void> requestSmsPermission() async {
    try {
      await _methodChannel.invokeMethod<void>('requestSmsPermission');
    } on MissingPluginException {
      // No-op when running outside Android.
    }
  }

  Future<void> openNotificationListenerSettings() async {
    try {
      await _methodChannel.invokeMethod<void>('openNotificationListenerSettings');
    } on MissingPluginException {
      // No-op when running outside Android.
    }
  }

  /// Parses and persists a raw event map emitted by native Android or tests.
  /// Returns `true` when a new non-duplicate transaction was inserted.
  Future<bool> ingestRawEventMap(
    Map<String, dynamic> raw, {
    AppSettings? overrideSettings,
  }) async {
    final sourceStr = (raw['source'] as String? ?? '').toLowerCase();
    final source = sourceStr == 'sms'
        ? TransactionSource.sms
        : TransactionSource.notification;

    final millis = raw['receivedAtMillis'] as int?;
    final receivedAt = millis != null && millis > 0
        ? DateTime.fromMillisecondsSinceEpoch(millis)
        : DateTime.now();

    final alert = RawFinancialAlert(
      source: source,
      sender: raw['sender'] as String?,
      packageName: raw['packageName'] as String?,
      title: raw['title'] as String?,
      body: raw['body'] as String? ?? '',
      receivedAt: receivedAt,
    );

    return ingestAlert(alert, overrideSettings: overrideSettings);
  }

  Future<bool> ingestAlert(
    RawFinancialAlert alert, {
    AppSettings? overrideSettings,
  }) async {
    final activeSettings = overrideSettings ??
        await repository.watchSettings().first.catchError((_) => _latestSettings);
    final parsed = parser.parse(alert, settings: activeSettings);
    if (parsed == null) return false;
    return repository.insertCapturedTransactionIfNew(parsed);
  }

  Future<void> dispose() async {
    await _settingsSub?.cancel();
    await _eventsSub?.cancel();
  }
}
