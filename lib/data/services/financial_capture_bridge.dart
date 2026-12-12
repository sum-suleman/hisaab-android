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
  const CapturePermissionStatus({required this.smsGranted});

  final bool smsGranted;
}

class CaptureScanResult {
  const CaptureScanResult({
    required this.scanned,
    required this.queued,
    required this.imported,
  });
  final int scanned;
  final int queued;
  final int imported;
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

/// Connects Android sender-restricted bank SMS capture to [PakistaniBankParser]
/// and Drift SQLite with FNV-1a deduplication.
class FinancialCaptureBridge {
  FinancialCaptureBridge({
    required this.repository,
    this.parser = const PakistaniBankParser(),
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _methodChannel =
           methodChannel ?? const MethodChannel('com.suleman.hisaab/capture'),
       _eventChannel =
           eventChannel ??
           const EventChannel('com.suleman.hisaab/capture_events');

  final TransactionRepository repository;
  final PakistaniBankParser parser;
  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  StreamSubscription<AppSettings>? _settingsSub;
  StreamSubscription<dynamic>? _eventsSub;
  AppSettings _latestSettings = const AppSettings();
  bool _smartFinancialAutoDetect = false;
  final Set<String> _claimedEventIds = <String>{};

  void start() {
    unawaited(
      repository.watchSettings().first.then((settings) async {
        _latestSettings = settings;
        try {
          await getDiagnostics();
          await syncAllowlists(settings);
          await scanRecentSmsInbox();
        } catch (error) {
          debugPrint('Capture initialization failed: $error');
        }
      }),
    );

    runZonedGuarded(
      () {
        _eventsSub ??= _eventChannel.receiveBroadcastStream().listen(
          (dynamic event) {
            if (event is Map) {
              final map = Map<String, dynamic>.from(event);
              unawaited(_handleLiveEvent(map));
            }
          },
          onError: (Object error, StackTrace stack) {
            debugPrint('Native capture event stream failed: $error');
          },
        );
      },
      (Object error, StackTrace stack) {
        debugPrint('Could not start native capture stream: $error');
      },
    );

    _settingsSub ??= repository.watchSettings().listen(
      (settings) {
        _latestSettings = settings;
        unawaited(syncAllowlists(settings));
      },
      onError: (Object error) {
        debugPrint('Capture settings stream error: $error');
      },
    );

    unawaited(drainQueuedEvents());
  }

  Future<void> _handleLiveEvent(Map<String, dynamic> map) async {
    final eventId = map['eventId'] as String?;
    if (eventId != null && !_claimedEventIds.add(eventId)) return;
    final inserted = await ingestRawEventMap(map);
    if (eventId != null && eventId.isNotEmpty) {
      await _updateCaptureStatus(eventId, _captureStatus(map, inserted));
      await _acknowledgeEventIds(<String>[eventId]);
    }
  }

  String _captureStatus(Map<String, dynamic> map, bool inserted) {
    if (inserted) return 'Imported';
    final body = '${map['title'] ?? ''} ${map['body'] ?? ''}'.toLowerCase();
    const noiseTokens = <String>[
      'otp',
      'one time password',
      'one-time password',
      'verification code',
      'passcode',
      'do not share',
    ];
    for (final token in noiseTokens) {
      if (body.contains(token)) {
        return 'Ignored (OTP/Promo)';
      }
    }
    final hasAmount = RegExp(r'(rs|pkr)[. ]*[0-9]').hasMatch(body);
    const txWords = <String>[
      'debited',
      'credited',
      'sent',
      'received',
      'paid',
      'purchase',
      'purchased',
      'withdrawn',
      'transferred',
      'transfer',
      'refund',
      'deposited',
      'payment',
      'ibft',
      'raast',
      'pos',
    ];
    final hasTransactionWord = txWords.any(body.contains);
    return hasAmount && hasTransactionWord ? 'Filtered (Duplicate)' : 'Ignored';
  }

  Future<void> _updateCaptureStatus(String eventId, String status) async {
    try {
      await _methodChannel.invokeMethod<bool>(
        'updateCaptureStatus',
        <String, dynamic>{'eventId': eventId, 'status': status},
      );
    } on MissingPluginException {
      // No-op outside Android.
    }
  }

  Future<void> _acknowledgeEventIds(List<String> ids) async {
    if (ids.isEmpty) return;
    try {
      await _methodChannel.invokeMethod<bool>(
        'acknowledgeEvents',
        <String, dynamic>{'ids': ids},
      );
    } on MissingPluginException {
      // No-op outside Android.
    }
  }

  Future<void> syncAllowlists(AppSettings settings) async {
    try {
      await _methodChannel.invokeMethod<bool>(
        'syncAllowlists',
        <String, dynamic>{
          'senders': settings.allowlistedSenders,
          'smartFinancialAutoDetect': _smartFinancialAutoDetect,
          'smsCaptureEnabled': settings.smsCaptureEnabled,
        },
      );
    } on MissingPluginException {
      // No-op on Linux desktop / unit tests without Android channel binding.
    }
  }

  Future<int> drainQueuedEvents() async {
    try {
      final rawList = await _methodChannel.invokeListMethod<dynamic>(
        'drainQueuedEvents',
      );
      if (rawList == null || rawList.isEmpty) return 0;
      var inserted = 0;
      final acknowledgedIds = <String>[];
      for (final item in rawList) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          final eventId = map['eventId'] as String?;
          if (eventId != null && !_claimedEventIds.add(eventId)) {
            acknowledgedIds.add(eventId);
            continue;
          }
          final wasInserted = await ingestRawEventMap(map);
          if (wasInserted) {
            inserted++;
          }
          if (eventId != null && eventId.isNotEmpty) {
            await _updateCaptureStatus(
              eventId,
              _captureStatus(map, wasInserted),
            );
            acknowledgedIds.add(eventId);
          }
        }
      }
      await _acknowledgeEventIds(acknowledgedIds);
      return inserted;
    } on MissingPluginException {
      return 0;
    }
  }

  Future<CaptureScanResult> scanRecentSmsInbox({DateTime? since}) async {
    try {
      final settings = await repository.watchSettings().first;
      final scan = await _methodChannel.invokeMapMethod<String, dynamic>(
        'scanRecentSmsInbox',
        <String, dynamic>{
          'sinceEpochMs': since?.millisecondsSinceEpoch ?? 0,
          'allowedSenders': settings.allowlistedSenders,
          'scanAllIfUnmatched': true,
        },
      );
      final imported = await drainQueuedEvents();
      return CaptureScanResult(
        scanned: scan?['scanned'] as int? ?? 0,
        queued: scan?['queued'] as int? ?? 0,
        imported: imported,
      );
    } on MissingPluginException {
      return const CaptureScanResult(scanned: 0, queued: 0, imported: 0);
    } on PlatformException catch (error) {
      debugPrint('SMS inbox scan failed: ${error.code}: ${error.message}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getDiagnostics() async {
    try {
      final value =
          await _methodChannel.invokeMapMethod<String, dynamic>(
            'getCaptureDiagnostics',
          ) ??
          <String, dynamic>{};
      _smartFinancialAutoDetect =
          value['smartFinancialAutoDetect'] as bool? ?? true;
      return value;
    } on MissingPluginException {
      return <String, dynamic>{};
    }
  }

  Future<void> setSmartFinancialAutoDetect(bool enabled) async {
    _smartFinancialAutoDetect = enabled;
    try {
      await _methodChannel.invokeMethod<bool>(
        'setSmartFinancialAutoDetect',
        <String, dynamic>{'enabled': enabled},
      );
    } on MissingPluginException {
      // No-op outside Android.
    }
  }

  Future<CapturePermissionStatus> getPermissionStatus() async {
    try {
      final map = await _methodChannel.invokeMapMethod<String, dynamic>(
        'getCapturePermissions',
      );
      return CapturePermissionStatus(smsGranted: map?['smsGranted'] == true);
    } on MissingPluginException {
      return const CapturePermissionStatus(smsGranted: false);
    }
  }

  Future<bool> requestSmsPermission() async {
    try {
      final granted = await _methodChannel.invokeMethod<bool>(
        'requestSmsPermission',
      );
      return granted ?? false;
    } on MissingPluginException {
      // No-op when running outside Android.
      return false;
    }
  }

  /// Parses and persists a raw SMS event map emitted by native Android or tests.
  /// Returns `true` when a new non-duplicate transaction was inserted.
  Future<bool> ingestRawEventMap(
    Map<String, dynamic> raw, {
    AppSettings? overrideSettings,
  }) async {
    final sourceStr = (raw['source'] as String? ?? 'sms').toLowerCase();
    if (sourceStr != 'sms') return false;

    final millis = raw['receivedAtMillis'] as int?;
    final receivedAt = millis != null && millis > 0
        ? DateTime.fromMillisecondsSinceEpoch(millis)
        : DateTime.now();

    final alert = RawFinancialAlert(
      source: TransactionSource.sms,
      sender: raw['sender'] as String?,
      body: raw['body'] as String? ?? '',
      receivedAt: receivedAt,
    );

    return ingestAlert(alert, overrideSettings: overrideSettings);
  }

  Future<bool> ingestAlert(
    RawFinancialAlert alert, {
    AppSettings? overrideSettings,
  }) async {
    final activeSettings =
        overrideSettings ??
        await repository.watchSettings().first.catchError(
          (_) => _latestSettings,
        );
    final captureSettings = _smartFinancialAutoDetect
        ? activeSettings.copyWith(
            allowlistedSenders:
                alert.source == TransactionSource.sms && alert.sender != null
                ? <String>{
                    ...activeSettings.allowlistedSenders,
                    alert.sender!,
                  }.toList()
                : activeSettings.allowlistedSenders,
          )
        : activeSettings;
    final parsed = parser.parse(alert, settings: captureSettings);
    if (parsed == null) return false;
    return repository.insertCapturedTransactionIfNew(parsed);
  }

  Future<void> dispose() async {
    await _settingsSub?.cancel();
    await _eventsSub?.cancel();
  }
}
