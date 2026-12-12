import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/providers/database_providers.dart';
import '../../data/services/app_lock_service.dart';
import '../../data/services/auth_controller.dart';
import '../../data/services/financial_capture_bridge.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/transaction_source.dart';
import '../../domain/services/pakistani_bank_parser.dart';
import '../common/hisaab_widgets.dart';

/// One allowlisted bank SMS sender.
@immutable
class AllowlistEntry {
  const AllowlistEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.enabled,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool enabled;
  final bool isCustom;

  AllowlistEntry copyWith({bool? enabled}) {
    return AllowlistEntry(
      id: id,
      title: title,
      subtitle: subtitle,
      enabled: enabled ?? this.enabled,
      isCustom: isCustom,
    );
  }
}

@immutable
class SettingsState {
  const SettingsState({
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.smsSenders,
    required this.appLockEnabled,
    required this.storeRawText,
  });

  final String displayName;
  final String email;
  final String? photoUrl;
  final List<AllowlistEntry> smsSenders;
  final bool appLockEnabled;
  final bool storeRawText;

  int get allowedSenders => smsSenders.where((e) => e.enabled).length;

  String get initial =>
      displayName.isEmpty ? '?' : displayName.substring(0, 1).toUpperCase();

  SettingsState copyWith({
    List<AllowlistEntry>? smsSenders,
    bool? appLockEnabled,
    bool? storeRawText,
  }) {
    return SettingsState(
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      smsSenders: smsSenders ?? this.smsSenders,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      storeRawText: storeRawText ?? this.storeRawText,
    );
  }
}

final appSettingsStreamProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(transactionRepositoryProvider).watchSettings();
});

final capturePermissionStatusProvider = FutureProvider<CapturePermissionStatus>(
  (ref) {
    return ref.watch(financialCaptureBridgeProvider).getPermissionStatus();
  },
);

final captureDiagnosticsProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return ref.watch(financialCaptureBridgeProvider).getDiagnostics();
});

class LastDriveBackupNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void markBackedUp() {
    state = 'Backed up ${DateFormat('h:mm a').format(DateTime.now())}';
  }
}

final lastDriveBackupProvider =
    NotifierProvider<LastDriveBackupNotifier, String?>(
      LastDriveBackupNotifier.new,
    );

class SettingsNotifier extends Notifier<SettingsState> {
  static const List<({String id, String title, String subtitle})>
  _catalogSenders = [
    (id: '8079', title: '8079', subtitle: 'Meezan Bank SMS'),
    (id: '80040', title: '80040', subtitle: 'Raqami'),
    (id: '4250', title: '4250', subtitle: 'HBL'),
    (id: '8425', title: '8425', subtitle: 'HBL'),
    (id: '8257', title: '8257', subtitle: 'UBL'),
    (id: '6222', title: '6222', subtitle: 'MCB'),
    (id: '8222', title: '8222', subtitle: 'MCB'),
    (id: '8287', title: '8287', subtitle: 'Bank Alfalah'),
    (id: '9080', title: '9080', subtitle: 'Allied Bank'),
    (id: '8870', title: '8870', subtitle: 'Askari Bank'),
    (id: '9779', title: '9779', subtitle: 'Askari Bank'),
    (id: '8756', title: '8756', subtitle: 'Faysal Bank'),
    (id: '9181', title: '9181', subtitle: 'Faysal Bank'),
    (id: '8558', title: '8558', subtitle: 'JazzCash SMS'),
    (id: '3737', title: '3737', subtitle: 'Easypaisa SMS'),
    (id: '8025', title: '8025', subtitle: 'Mashreq Bank SMS'),
    (id: 'MeezanBank', title: 'MeezanBank', subtitle: 'Meezan Bank'),
    (id: 'Meezan', title: 'Meezan', subtitle: 'Meezan Bank'),
    (id: 'Mashreq', title: 'Mashreq', subtitle: 'Mashreq Bank'),
    (id: 'MashreqBank', title: 'MashreqBank', subtitle: 'Mashreq Bank'),
    (id: 'Raqami', title: 'Raqami', subtitle: 'Raqami'),
    (id: 'HBL', title: 'HBL', subtitle: 'Habib Bank'),
    (id: 'UBL', title: 'UBL', subtitle: 'United Bank'),
    (id: 'MCB', title: 'MCB', subtitle: 'MCB Bank'),
    (id: 'Alfalah', title: 'Alfalah', subtitle: 'Bank Alfalah'),
    (id: 'AlliedBank', title: 'AlliedBank', subtitle: 'Allied Bank'),
    (id: 'ABL', title: 'ABL', subtitle: 'Allied Bank'),
    (id: 'AskariBank', title: 'AskariBank', subtitle: 'Askari Bank'),
    (id: 'FaysalBank', title: 'FaysalBank', subtitle: 'Faysal Bank'),
    (id: 'JazzCash', title: 'JazzCash', subtitle: 'JazzCash SMS'),
    (id: 'Easypaisa', title: 'Easypaisa', subtitle: 'Easypaisa SMS'),
  ];

  AppSettings? _workingSettings;
  bool _awaitingStreamEcho = false;
  Future<void> _writeQueue = Future<void>.value();

  AppSettings get _currentDomainSettings =>
      _workingSettings ??
      ref.read(appSettingsStreamProvider).asData?.value ??
      const AppSettings();

  @override
  SettingsState build() {
    ref.listen<AsyncValue<AppSettings>>(appSettingsStreamProvider, (_, next) {
      final value = next.asData?.value;
      if (value == null) return;
      if (_awaitingStreamEcho) {
        _awaitingStreamEcho = false;
        return;
      }
      _workingSettings = value;
      state = _mapToState(value);
    });

    final streamSettings = ref.read(appSettingsStreamProvider).asData?.value;
    final settings = streamSettings ?? _workingSettings ?? const AppSettings();
    _workingSettings = settings;
    return _mapToState(settings);
  }

  SettingsState _mapToState(AppSettings settings) {
    final allowedSenderSet = settings.allowlistedSenders
        .map((s) => s.trim().toLowerCase())
        .toSet();

    final knownSenderKeys = _catalogSenders
        .map((e) => e.id.toLowerCase())
        .toSet();

    final smsEntries = <AllowlistEntry>[
      for (final item in _catalogSenders)
        AllowlistEntry(
          id: item.id,
          title: item.title,
          subtitle: item.subtitle,
          enabled: allowedSenderSet.contains(item.id.toLowerCase()),
        ),
      for (final custom in settings.allowlistedSenders)
        if (custom.trim().isNotEmpty &&
            !knownSenderKeys.contains(custom.trim().toLowerCase()))
          AllowlistEntry(
            id: custom.trim(),
            title: custom.trim(),
            subtitle: 'Custom sender',
            enabled: true,
            isCustom: true,
          ),
    ];

    return SettingsState(
      displayName: settings.displayName.isEmpty
          ? 'Guest'
          : settings.displayName,
      email: settings.email,
      photoUrl: settings.photoUrl,
      appLockEnabled: settings.biometricLockEnabled,
      storeRawText: settings.storeRawText,
      smsSenders: smsEntries,
    );
  }

  Future<void> _updateAndPersist(
    AppSettings updated, {
    bool syncAllowlist = false,
  }) {
    _workingSettings = updated;
    _awaitingStreamEcho = true;
    state = _mapToState(updated);
    final repo = ref.read(transactionRepositoryProvider);
    final bridge = ref.read(financialCaptureBridgeProvider);
    _writeQueue = _writeQueue.then((_) async {
      await repo.updateSettings(updated);
      if (syncAllowlist) {
        await bridge.syncAllowlists(updated);
      }
    });
    return _writeQueue;
  }

  Future<void> toggleSender(String id, bool value) {
    final current = _currentDomainSettings;
    final next = List<String>.from(current.allowlistedSenders);
    final normalized = id.trim().toLowerCase();
    next.removeWhere((s) => s.trim().toLowerCase() == normalized);
    if (value) {
      next.add(id.trim());
    }
    return _updateAndPersist(
      current.copyWith(allowlistedSenders: next),
      syncAllowlist: true,
    );
  }



  /// Returns an error message, or null when the sender was added.
  String? addSender(String raw) {
    final trimmed = raw.trim();
    final compact = trimmed.replaceAll(RegExp(r'[\s\-]'), '');
    final isPkMobile = RegExp(r'^(?:\+?92|0)3[0-9]{9}$').hasMatch(compact);
    final isShortcode = RegExp(r'^[A-Za-z0-9\-]{3,16}$').hasMatch(trimmed);
    if (!isPkMobile && !isShortcode) {
      return 'Enter a bank ID (e.g. 8558, MeezanBank) or 03XXXXXXXXX number';
    }
    final id = isPkMobile
        ? (compact.startsWith('+92')
              ? '0${compact.substring(3)}'
              : (compact.startsWith('92')
                    ? '0${compact.substring(2)}'
                    : compact))
        : trimmed;
    if (state.smsSenders.any((e) => e.id.toLowerCase() == id.toLowerCase())) {
      return 'That sender is already in your list';
    }
    final current = _currentDomainSettings;
    final next = <String>[...current.allowlistedSenders, id];
    unawaited(
      _updateAndPersist(
        current.copyWith(allowlistedSenders: next),
        syncAllowlist: true,
      ),
    );
    return null;
  }

  Future<void> removeCustomSender(String id) => toggleSender(id, false);

  Future<bool> requestAndroidSmsAccess() async {
    final granted = await ref
        .read(financialCaptureBridgeProvider)
        .requestSmsPermission();
    ref.invalidate(capturePermissionStatusProvider);
    final current = _currentDomainSettings;
    await _updateAndPersist(
      current.copyWith(smsCaptureEnabled: granted),
      syncAllowlist: true,
    );
    if (granted) {
      await ref.read(financialCaptureBridgeProvider).scanRecentSmsInbox();
      ref.invalidate(captureDiagnosticsProvider);
    }
    return granted;
  }



  Future<bool> setAppLock(bool value) async {
    if (value) {
      final supported = await ref
          .read(biometricAuthenticatorProvider)
          .isDeviceSupported();
      if (!supported) {
        return false;
      }
    }
    final current = _currentDomainSettings;
    await _updateAndPersist(current.copyWith(biometricLockEnabled: value));
    return true;
  }

  Future<void> setStoreRawText(bool value) {
    final current = _currentDomainSettings;
    return _updateAndPersist(current.copyWith(storeRawText: value));
  }

  Future<void> updateProfile({String? displayName, bool clearPhoto = false}) {
    final current = _currentDomainSettings;
    return _updateAndPersist(
      current.copyWith(
        displayName: displayName ?? current.displayName,
        photoUrl: clearPhoto ? null : current.photoUrl,
      ),
    );
  }

  Future<void> setBudgetAlertPrefsJson(String value) {
    final current = _currentDomainSettings;
    return _updateAndPersist(current.copyWith(budgetAlertPrefsJson: value));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);



void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Settings tab: Control & Capture Center (Profile & Cloud, Live Auto-Capture,
/// Banks & Wallets Manager, Security, Appearance & Data).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _bankSearchCtl = TextEditingController();
  String _bankQuery = '';
  bool _diagnosticsExpanded = false;
  bool _backingUpDrive = false;

  @override
  void dispose() {
    _bankSearchCtl.dispose();
    super.dispose();
  }

  void _openManager(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AllowlistManagerScreen(),
      ),
    );
  }

  Future<void> _showProfileSheet(
    BuildContext context,
    WidgetRef ref,
    SettingsState state,
  ) async {
    final controller = TextEditingController(
      text: state.displayName == 'Guest' ? '' : state.displayName,
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final c = sheetContext.hc;
        final s = sheetContext.ts;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Update profile', style: s.titleL),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  style: s.bodyL,
                  decoration: HisaabInput.decoration(
                    sheetContext,
                    hint: 'Display name (e.g. Suleman Shahzad)',
                    prefixIcon: const Icon(Icons.person_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (state.photoUrl != null && state.photoUrl!.isNotEmpty)
                      Expanded(
                        child: HisaabSecondaryButton(
                          label: const Text('Remove photo'),
                          onPressed: () async {
                            await ref
                                .read(settingsProvider.notifier)
                                .updateProfile(clearPhoto: true);
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                            if (context.mounted) {
                              _toast(context, 'Profile photo removed.');
                            }
                          },
                        ),
                      ),
                    if (state.photoUrl != null && state.photoUrl!.isNotEmpty)
                      const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          final name = controller.text.trim();
                          await ref
                              .read(settingsProvider.notifier)
                              .updateProfile(
                                displayName: name.isEmpty ? 'Guest' : name,
                              );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          if (context.mounted) {
                            _toast(context, 'Profile updated.');
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: c.onPrimary,
                        ),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    controller.dispose();
  }

  Future<void> _showLegalSheet(
    BuildContext context, {
    required String title,
    required List<String> points,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final c = sheetContext.hc;
        final s = sheetContext.ts;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: s.titleL),
              const SizedBox(height: 4),
              Text(
                'Summary & local-first commitments',
                style: s.caption.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: 14),
              for (final point in points)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(point, style: s.bodyL)),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              HisaabSecondaryButton(
                label: const Text('Close'),
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmRawText(
    BuildContext context,
    WidgetRef ref,
    bool value,
  ) async {
    if (!value) {
      await ref.read(settingsProvider.notifier).setStoreRawText(false);
      return;
    }
    final c = context.hc;
    final s = context.ts;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisaabRadius.card),
        ),
        title: Text('Store raw text on this device?', style: s.titleM),
        content: Text(
          'Raw messages stay on your phone and are never uploaded. Turn this on only if you want to re-check how a transaction was read.',
          style: s.bodyM.copyWith(color: c.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Turn on'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(settingsProvider.notifier).setStoreRawText(true);
    }
  }

  Future<void> _showBudgetAlertSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final raw =
        ref
            .read(appSettingsStreamProvider)
            .asData
            ?.value
            .budgetAlertPrefsJson ??
        '{}';
    Map<String, dynamic> prefs;
    try {
      prefs = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      prefs = <String, dynamic>{};
    }
    var at80 = prefs['at80'] as bool? ?? true;
    var at100 = prefs['at100'] as bool? ?? true;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Budget alerts', style: context.ts.titleM),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notify at 80% of budget'),
                  value: at80,
                  onChanged: (value) {
                    setSheetState(() => at80 = value);
                    unawaited(
                      ref
                          .read(settingsProvider.notifier)
                          .setBudgetAlertPrefsJson(
                            jsonEncode(<String, bool>{
                              'at80': at80,
                              'at100': at100,
                            }),
                          ),
                    );
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notify at 100% of budget'),
                  value: at100,
                  onChanged: (value) {
                    setSheetState(() => at100 = value);
                    unawaited(
                      ref
                          .read(settingsProvider.notifier)
                          .setBudgetAlertPrefsJson(
                            jsonEncode(<String, bool>{
                              'at80': at80,
                              'at100': at100,
                            }),
                          ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final c = context.hc;
    final s = context.ts;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HisaabRadius.card),
        ),
        title: Text('Delete account and all data?', style: s.titleM),
        content: Text(
          'This permanently erases your account and all data on this device and in the cloud. It cannot be undone.',
          style: s.bodyM.copyWith(color: c.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.expense),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(authControllerProvider.notifier).deleteAccountAndData();
      if (context.mounted) _toast(context, 'All local data has been erased.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final lastBackup = ref.watch(lastDriveBackupProvider);

    final query = _bankQuery.trim().toLowerCase();
    final filteredSenders = query.isEmpty
        ? state.smsSenders
        : state.smsSenders
              .where(
                (e) =>
                    e.title.toLowerCase().contains(query) ||
                    e.subtitle.toLowerCase().contains(query),
              )
              .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text('Control & Capture', style: s.headline),
        const SizedBox(height: 2),
        Text(
          'Cloud backup, live bank SMS capture, and sender allowlists.',
          style: s.caption.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: 16),

        // 1. Profile & Cloud Card
        HisaabCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _showProfileSheet(context, ref, state),
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: c.primary,
                            backgroundImage:
                                (state.photoUrl?.isNotEmpty ?? false)
                                ? NetworkImage(state.photoUrl!)
                                : null,
                            child: (state.photoUrl?.isNotEmpty ?? false)
                                ? null
                                : Text(
                                    state.initial,
                                    style: s.amount.copyWith(
                                      fontSize: 26,
                                      color: c.onPrimary,
                                    ),
                                  ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: c.card,
                                shape: BoxShape.circle,
                                border: Border.all(color: c.border),
                              ),
                              child: Icon(
                                Icons.edit_rounded,
                                size: 12,
                                color: c.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(state.displayName, style: s.titleM),
                        if (state.email.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            state.email,
                            style: s.caption.copyWith(color: c.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 6),
                        HisaabPill(
                          label: lastBackup ?? 'Drive backup ready',
                          background: c.primaryContainer,
                          foreground: c.primary,
                          icon: Icons.cloud_done_rounded,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _backingUpDrive
                          ? null
                          : () async {
                              setState(() => _backingUpDrive = true);
                              await triggerExport(
                                context,
                                ExportFormat.googleDrive,
                              );
                              if (!mounted) return;
                              ref
                                  .read(lastDriveBackupProvider.notifier)
                                  .markBackedUp();
                              setState(() => _backingUpDrive = false);
                            },
                      icon: _backingUpDrive
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.cloud_upload_rounded, size: 18),
                      label: Text(
                        _backingUpDrive ? 'Backing up…' : 'Backup to Drive',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 2. Live Auto-Capture Card
        Text('Live Auto-Capture', style: s.titleM),
        const SizedBox(height: 2),
        Text(
          'Real-time Android bank SMS capture status.',
          style: s.caption.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: 12),
        Consumer(
          builder: (context, innerRef, _) {
            final perms = innerRef
                .watch(capturePermissionStatusProvider)
                .asData
                ?.value;
            final diagnostics =
                innerRef.watch(captureDiagnosticsProvider).asData?.value ??
                const <String, dynamic>{};
            final smsOk = perms?.smsGranted ?? false;
            final lastSync = diagnostics['lastSyncTimestamp'] as int? ?? 0;
            final entries =
                (diagnostics['recentLog'] as List<dynamic>? ??
                        const <dynamic>[])
                    .reversed
                    .take(15);

            return HisaabCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 6),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: HisaabPill(
                        label: smsOk ? 'SMS: Active' : 'SMS: Needs Access',
                        background: smsOk ? c.primaryContainer : c.reviewBg,
                        foreground: smsOk ? c.primary : c.review,
                        icon: smsOk
                            ? Icons.check_circle_rounded
                            : Icons.sms_failed_rounded,
                      ),
                    ),
                  ),
                  _SettingTile(
                    icon: Icons.mark_email_read_rounded,
                    title: 'Bank SMS Capture',
                    subtitle: smsOk
                        ? 'Granted (strict sender allowlist active)'
                        : 'Tap to grant RECEIVE_SMS & READ_SMS',
                    trailing: Switch(
                      value: smsOk,
                      onChanged: (_) async {
                        HapticFeedback.selectionClick();
                        final ok = await notifier.requestAndroidSmsAccess();
                        if (context.mounted) {
                          _toast(
                            context,
                            ok ? 'SMS capture permission granted.' : 'SMS permission is required to read bank alerts.',
                          );
                        }
                      },
                    ),
                    onTap: () => unawaited(notifier.requestAndroidSmsAccess()),
                  ),
                  Divider(color: c.border),
                  _SettingTile(
                    icon: Icons.sync_rounded,
                    title: 'Scan SMS Inbox & Sync Now',
                    subtitle: lastSync == 0
                        ? 'Queued events: ${diagnostics['queuedCount'] ?? 0}'
                        : 'Last sync: ${DateFormat('h:mm a').format(DateTime.fromMillisecondsSinceEpoch(lastSync).toLocal())} · Queued: ${diagnostics['queuedCount'] ?? 0}',
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: c.primary,
                    ),
                    onTap: () async {
                      final scan = await innerRef
                          .read(financialCaptureBridgeProvider)
                          .scanRecentSmsInbox();
                      innerRef.invalidate(capturePermissionStatusProvider);
                      innerRef.invalidate(captureDiagnosticsProvider);
                      if (context.mounted) {
                        _toast(
                          context,
                          'Scanned ${scan.scanned} SMS • Imported ${scan.imported} new transfers',
                        );
                      }
                    },
                  ),
                  Divider(color: c.border),
                  _SettingTile(
                    icon: Icons.troubleshoot_rounded,
                    title: 'Capture Diagnostics & Inspector',
                    subtitle: _diagnosticsExpanded
                        ? 'Tap to collapse log & parser tools'
                        : 'Inspect intercepted alerts & test parser',
                    trailing: Icon(
                      _diagnosticsExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: c.textMuted,
                    ),
                    onTap: () => setState(
                      () => _diagnosticsExpanded = !_diagnosticsExpanded,
                    ),
                  ),
                  if (_diagnosticsExpanded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Smart Financial Auto-Detect'),
                            subtitle: const Text(
                              'Find transaction alerts from bank SMS sender IDs automatically.',
                            ),
                            value:
                                diagnostics['smartFinancialAutoDetect']
                                    as bool? ??
                                true,
                            onChanged: (value) async {
                              await innerRef
                                  .read(financialCaptureBridgeProvider)
                                  .setSmartFinancialAutoDetect(value);
                              await innerRef
                                  .read(financialCaptureBridgeProvider)
                                  .syncAllowlists(
                                    innerRef
                                            .read(appSettingsStreamProvider)
                                            .asData
                                            ?.value ??
                                        const AppSettings(),
                                  );
                              innerRef.invalidate(captureDiagnosticsProvider);
                            },
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              TextButton.icon(
                                onPressed: () async {
                                  final scan = await innerRef
                                      .read(financialCaptureBridgeProvider)
                                      .scanRecentSmsInbox();
                                  innerRef.invalidate(
                                    captureDiagnosticsProvider,
                                  );
                                  if (context.mounted) {
                                    _toast(
                                      context,
                                      'Scanned ${scan.scanned} SMS • Imported ${scan.imported} new transfers',
                                    );
                                  }
                                },
                                icon: const Icon(Icons.search_rounded),
                                label: const Text('Scan SMS Inbox Now'),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  const parser = PakistaniBankParser();
                                  const sample =
                                      'Meezan: Rs.1,250.00 debited via Raast to MUHAMMAD ALI';
                                  final parsed = parser.parse(
                                    RawFinancialAlert(
                                      source: TransactionSource.sms,
                                      sender: '8558',
                                      body: sample,
                                      receivedAt: DateTime.now(),
                                    ),
                                  );
                                  _toast(
                                    context,
                                    parsed == null
                                        ? 'Sample was ignored by the parser.'
                                        : 'Parser found ${parsed.amount.abs().toStringAsFixed(2)} PKR • ${parsed.shopName}',
                                  );
                                },
                                icon: const Icon(Icons.rule_rounded),
                                label: const Text(
                                  'Test Parser with Sample SMS',
                                ),
                              ),
                            ],
                          ),
                          if (entries.isNotEmpty) ...[
                            const Divider(),
                            Text('Recent Intercepted Log', style: s.labelM),
                            for (final raw in entries)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  () {
                                    try {
                                      final item = jsonDecode(
                                        raw as String,
                                      ) as Map<String, dynamic>;
                                      final body =
                                          (item['body'] as String? ?? '')
                                              .replaceAll(RegExp(r'\s+'), ' ');
                                      return '${item['status'] ?? 'Seen'} • ${item['source'] ?? ''} • ${body.length > 90 ? '${body.substring(0, 90)}…' : body}';
                                    } catch (_) {
                                      return 'Capture event';
                                    }
                                  }(),
                                  style: s.caption.copyWith(color: c.textMuted),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),

        // 3. Banks & Wallets Manager
        Text('Banks & Wallets Manager', style: s.titleM),
        const SizedBox(height: 2),
        Text(
          'Hisaab reads SMS only from the bank senders you switch on.',
          style: s.caption.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bankSearchCtl,
          style: s.bodyM,
          onChanged: (value) => setState(() => _bankQuery = value),
          decoration: HisaabInput.decoration(
            context,
            hint: 'Search Meezan, HBL, Mashreq, Raqami…',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: _bankQuery.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _bankSearchCtl.clear();
                      setState(() => _bankQuery = '');
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        _AllowlistGroup(
          title: 'Allowed Bank SMS Senders',
          icon: Icons.sms_rounded,
          countLabel:
              '${state.allowedSenders} of ${state.smsSenders.length} allowed',
          entries: filteredSenders,
          onToggle: (id, value) {
            HapticFeedback.selectionClick();
            notifier.toggleSender(id, value);
          },
          onOpen: () => _openManager(context),
        ),
        const SizedBox(height: 24),

        // 4. Security, Appearance & Data
        Text('Security, Appearance & Data', style: s.titleM),
        const SizedBox(height: 12),
        HisaabCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SettingTile(
                icon: Icons.lock_rounded,
                title: 'Fingerprint / PIN app lock',
                subtitle: 'Ask to unlock when opening Hisaab',
                trailing: Switch(
                  value: state.appLockEnabled,
                  onChanged: (value) async {
                    HapticFeedback.selectionClick();
                    final ok = await notifier.setAppLock(value);
                    if (!ok && context.mounted) {
                      _toast(
                        context,
                        'No fingerprint, PIN or screen lock is set up on this device.',
                      );
                    }
                  },
                ),
              ),
              Divider(color: c.border),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: c.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.palette_rounded,
                            size: 18,
                            color: c.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Appearance', style: s.labelM),
                              Text(
                                'System, Light, or Obsidian Dark',
                                style: s.caption.copyWith(color: c.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {themeMode},
                        onSelectionChanged: (sel) {
                          HapticFeedback.selectionClick();
                          ref
                              .read(themeModeProvider.notifier)
                              .setMode(sel.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: c.border),
              _SettingTile(
                icon: Icons.grid_on_rounded,
                title: 'Export Excel (.xlsx)',
                subtitle: 'Formatted workbook with category totals',
                trailing: Icon(Icons.chevron_right_rounded, color: c.primary),
                onTap: () => triggerExport(context, ExportFormat.excel),
              ),
              Divider(color: c.border),
              _SettingTile(
                icon: Icons.notifications_active_rounded,
                title: 'Budget alerts',
                subtitle: 'Choose when Hisaab warns about your budget',
                trailing: Icon(Icons.chevron_right_rounded, color: c.textMuted),
                onTap: () => _showBudgetAlertSheet(context, ref),
              ),
              Divider(color: c.border),
              _SettingTile(
                icon: Icons.description_rounded,
                title: 'Store raw SMS text locally',
                subtitle: 'Off by default. Raw text never leaves this device.',
                trailing: Switch(
                  value: state.storeRawText,
                  onChanged: (value) => _confirmRawText(context, ref, value),
                ),
              ),
              Divider(color: c.border),
              _SettingTile(
                icon: Icons.shield_rounded,
                title: 'Privacy Policy',
                trailing: Icon(Icons.chevron_right_rounded, color: c.textMuted),
                onTap: () => _showLegalSheet(
                  context,
                  title: 'Privacy Policy',
                  points: const <String>[
                    'Hisaab reads only the bank SMS senders you switch on.',
                    'Personal chats and one-time passwords are never read.',
                    'Raw messages stay on your phone and are never uploaded.',
                    'You can export or delete all of your data at any time.',
                  ],
                ),
              ),
              Divider(color: c.border),
              _SettingTile(
                icon: Icons.article_rounded,
                title: 'Terms of Service',
                trailing: Icon(Icons.chevron_right_rounded, color: c.textMuted),
                onTap: () => _showLegalSheet(
                  context,
                  title: 'Terms of Service',
                  points: const <String>[
                    'Hisaab is a personal tracking tool and does not move money.',
                    'Figures come from your messages and entries, so review them before relying on them.',
                    'You are responsible for keeping your device and sign-in details secure.',
                    'You can stop using Hisaab and delete your account at any time.',
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).signOut();
            if (context.mounted) _toast(context, 'Signed out.');
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign Out'),
        ),
        const SizedBox(height: 24),
        Text('Danger Zone', style: s.labelM.copyWith(color: c.expense)),
        const SizedBox(height: 8),
        Material(
          color: c.expenseBg,
          shape: StadiumBorder(
            side: BorderSide(color: c.expense.withValues(alpha: 0.6)),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => _confirmDelete(context, ref),
            child: SizedBox(
              height: 52,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_rounded, size: 20, color: c.expense),
                  const SizedBox(width: 8),
                  Text(
                    'Delete Account & All Data',
                    style: s.labelL.copyWith(color: c.expense),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'This permanently erases your account and all data on this device and in the cloud. It cannot be undone.',
          textAlign: TextAlign.center,
          style: s.caption.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: 16),
        Text(
          'Hisaab v1.0.0',
          textAlign: TextAlign.center,
          style: s.caption.copyWith(color: c.textMuted),
        ),
      ],
    );
  }
}

/// Card with a navigation header row and one toggle row per allowlist entry.
class _AllowlistGroup extends StatelessWidget {
  const _AllowlistGroup({
    required this.title,
    required this.icon,
    required this.countLabel,
    required this.entries,
    required this.onToggle,
    required this.onOpen,
  });

  final String title;
  final IconData icon;
  final String countLabel;
  final List<AllowlistEntry> entries;
  final void Function(String id, bool value) onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return HisaabCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _SettingTile(
            icon: icon,
            title: title,
            subtitle: countLabel,
            titleStyle: s.labelL,
            trailing: Icon(Icons.chevron_right_rounded, color: c.textMuted),
            onTap: onOpen,
          ),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Text(
                'No matching banks or wallets.',
                style: s.caption.copyWith(color: c.textMuted),
              ),
            ),
          for (final entry in entries) ...[
            Divider(color: c.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
              child: Row(
                children: [
                  _BrandMonogram(title: entry.title),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.title, style: s.labelM),
                        Text(
                          entry.subtitle,
                          style: s.caption.copyWith(color: c.textMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: entry.enabled,
                    onChanged: (value) => onToggle(entry.id, value),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BrandMonogram extends StatelessWidget {
  const _BrandMonogram({required this.title});

  final String title;

  static Color _brandColor(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('meezan') || lower.contains('8079')) {
      return const Color(0xFF0E7C5B);
    }
    if (lower.contains('hbl')) return const Color(0xFF006B3F);
    if (lower.contains('ubl')) return const Color(0xFF1D62B5);
    if (lower.contains('mcb')) return const Color(0xFFB7791F);
    if (lower.contains('alfalah')) return const Color(0xFFC53030);
    if (lower.contains('jazzcash')) return const Color(0xFFB91C1C);
    if (lower.contains('easypaisa')) return const Color(0xFF15803D);
    if (lower.contains('raast')) return const Color(0xFF4F46E5);
    return const Color(0xFF0D9488);
  }

  @override
  Widget build(BuildContext context) {
    final bg = _brandColor(title);
    final letter = title.isEmpty ? '?' : title.substring(0, 1).toUpperCase();
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: bg.withValues(alpha: 0.35)),
      ),
      child: Text(
        letter,
        style: context.ts.labelM.copyWith(
          color: bg,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleStyle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: c.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: titleStyle ?? s.labelM),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Full-screen manager for the Strict Allowlist (allowed bank SMS senders).
class AllowlistManagerScreen extends ConsumerStatefulWidget {
  const AllowlistManagerScreen({super.key});

  @override
  ConsumerState<AllowlistManagerScreen> createState() =>
      _AllowlistManagerScreenState();
}

class _AllowlistManagerScreenState
    extends ConsumerState<AllowlistManagerScreen> {
  final TextEditingController _newEntry = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _newEntry.dispose();
    super.dispose();
  }

  void _add() {
    final notifier = ref.read(settingsProvider.notifier);
    final error = notifier.addSender(_newEntry.text);
    setState(() => _error = error);
    if (error == null) {
      _newEntry.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final entries = state.smsSenders;
    final allowed = entries.where((e) => e.enabled).length;

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 20, 28),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Allowed Bank SMS Senders',
                      style: s.titleL,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 0, 16),
                child: Text(
                  'Hisaab reads SMS only from the sender IDs you switch on. $allowed of ${entries.length} allowed.',
                  style: s.bodyM.copyWith(color: c.textMuted),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: HisaabCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < entries.length; i++) ...[
                        if (i > 0) Divider(color: c.border),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(entries[i].title, style: s.labelL),
                                    Text(
                                      entries[i].subtitle,
                                      style: s.caption.copyWith(
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (entries[i].isCustom)
                                IconButton(
                                  tooltip: 'Remove',
                                  onPressed: () => notifier.removeCustomSender(
                                    entries[i].id,
                                  ),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: c.expense,
                                    size: 20,
                                  ),
                                ),
                              Switch(
                                value: entries[i].enabled,
                                onChanged: (value) => notifier.toggleSender(
                                  entries[i].id,
                                  value,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 24, 0, 0),
                child: Text(
                  'Add a sender ID',
                  style: s.titleM,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 2, 0, 10),
                child: Text(
                  'The sender ID is the name shown at the top of a bank SMS, such as MeezanBank, 8558, or Raqami.',
                  style: s.caption.copyWith(color: c.textMuted),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newEntry,
                        style: s.bodyL,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _add(),
                        onChanged: (_) {
                          if (_error != null) setState(() => _error = null);
                        },
                        decoration: HisaabInput.decoration(
                          context,
                          hint: 'e.g. AlfalahBnk',
                          errorText: _error,
                          prefixIcon: const Icon(
                            Icons.sms_rounded,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        onPressed: _add,
                        child: const Text('Add'),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 0, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_rounded, size: 16, color: c.textMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Senders that are not in this list are never read. SMS permission can be revoked at any time in Android settings.',
                        style: s.caption.copyWith(color: c.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
