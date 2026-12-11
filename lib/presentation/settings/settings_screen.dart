import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/providers/database_providers.dart';
import '../../data/services/auth_controller.dart';
import '../../data/services/financial_capture_bridge.dart';
import '../../domain/models/app_settings.dart';
import '../common/hisaab_widgets.dart';

/// One allowlisted bank SMS sender or banking app.
@immutable
class AllowlistEntry {
  const AllowlistEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.enabled,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool enabled;

  AllowlistEntry copyWith({bool? enabled}) {
    return AllowlistEntry(
      id: id,
      title: title,
      subtitle: subtitle,
      enabled: enabled ?? this.enabled,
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
    required this.bankingApps,
    required this.appLockEnabled,
    required this.storeRawText,
  });

  final String displayName;
  final String email;
  final String? photoUrl;
  final List<AllowlistEntry> smsSenders;
  final List<AllowlistEntry> bankingApps;
  final bool appLockEnabled;
  final bool storeRawText;

  int get allowedSenders => smsSenders.where((e) => e.enabled).length;
  int get allowedApps => bankingApps.where((e) => e.enabled).length;

  String get initial =>
      displayName.isEmpty ? '?' : displayName.substring(0, 1).toUpperCase();

  SettingsState copyWith({
    List<AllowlistEntry>? smsSenders,
    List<AllowlistEntry>? bankingApps,
    bool? appLockEnabled,
    bool? storeRawText,
  }) {
    return SettingsState(
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      smsSenders: smsSenders ?? this.smsSenders,
      bankingApps: bankingApps ?? this.bankingApps,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      storeRawText: storeRawText ?? this.storeRawText,
    );
  }
}

final appSettingsStreamProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(transactionRepositoryProvider).watchSettings();
});

final capturePermissionStatusProvider =
    FutureProvider<CapturePermissionStatus>((ref) {
  return ref.watch(financialCaptureBridgeProvider).getPermissionStatus();
});

class SettingsNotifier extends Notifier<SettingsState> {
  static const List<({String id, String title, String subtitle})> _catalogSenders = [
    (id: '8558', title: '8558', subtitle: 'Bank alerts'),
    (id: 'Meezan', title: 'Meezan', subtitle: 'Meezan Bank'),
    (id: 'HBL', title: 'HBL', subtitle: 'Habib Bank'),
    (id: 'UBL', title: 'UBL', subtitle: 'United Bank'),
    (id: 'MCB', title: 'MCB', subtitle: 'MCB Bank'),
    (id: 'Alfalah', title: 'Alfalah', subtitle: 'Bank Alfalah'),
  ];

  static const List<({String id, String title, String subtitle})> _catalogApps = [
    (
      id: 'com.sadapay.app',
      title: 'SadaPay',
      subtitle: 'Push notifications',
    ),
    (
      id: 'com.nayapay.app',
      title: 'NayaPay',
      subtitle: 'Push notifications',
    ),
    (
      id: 'com.techlogix.mobilinkcustomer',
      title: 'JazzCash',
      subtitle: 'Push notifications',
    ),
    (
      id: 'pk.com.telenor.phoenix',
      title: 'EasyPaisa',
      subtitle: 'Push notifications',
    ),
  ];


  AppSettings get _currentDomainSettings =>
      ref.read(appSettingsStreamProvider).asData?.value ?? const AppSettings();

  @override
  SettingsState build() {
    final settings = _currentDomainSettings;
    final allowedSenderSet = settings.allowlistedSenders
        .map((s) => s.trim().toLowerCase())
        .toSet();
    final allowedPackageSet = settings.allowlistedPackages
        .map((p) => p.trim().toLowerCase())
        .toSet();

    final knownSenderKeys =
        _catalogSenders.map((e) => e.id.toLowerCase()).toSet();

    final smsEntries = <AllowlistEntry>[
      for (final item in _catalogSenders)
        AllowlistEntry(
          id: item.id,
          title: item.title,
          subtitle: item.subtitle,
          enabled: allowedSenderSet.contains(item.id.toLowerCase()),
        ),
      for (final custom in settings.allowlistedSenders)
        if (!knownSenderKeys.contains(custom.trim().toLowerCase()) &&
            !const {'sadapay', 'nayapay', 'jazzcash', 'easypaisa', '3737', '8287', '8116', '8069', '9987', '9004'}
                .contains(custom.trim().toLowerCase()))
          AllowlistEntry(
            id: custom.trim(),
            title: custom.trim(),
            subtitle: 'Custom sender',
            enabled: true,
          ),
    ];

    final appEntries = <AllowlistEntry>[
      for (final item in _catalogApps)
        AllowlistEntry(
          id: item.id,
          title: item.title,
          subtitle: item.subtitle,
          enabled: allowedPackageSet.contains(item.id.toLowerCase()),
        ),
    ];

    return SettingsState(
      displayName: settings.displayName.isEmpty ? 'Guest' : settings.displayName,
      email: settings.email,
      photoUrl: settings.photoUrl,
      appLockEnabled: settings.biometricLockEnabled,
      storeRawText: settings.storeRawText,
      smsSenders: smsEntries,
      bankingApps: appEntries,
    );
  }

  void _persistAndSyncAllowlist(AppSettings updated) {
    unawaited(
      ref.read(transactionRepositoryProvider).updateSettings(updated),
    );
    unawaited(
      ref.read(financialCaptureBridgeProvider).syncAllowlists(updated),
    );
  }

  void toggleSender(String id, bool value) {
    final current = _currentDomainSettings;
    final next = List<String>.from(current.allowlistedSenders);
    final normalized = id.trim().toLowerCase();
    next.removeWhere((s) => s.trim().toLowerCase() == normalized);
    if (value) {
      next.add(id.trim());
    }
    _persistAndSyncAllowlist(current.copyWith(allowlistedSenders: next));
  }

  void toggleApp(String id, bool value) {
    final current = _currentDomainSettings;
    final next = List<String>.from(current.allowlistedPackages);
    final normalized = id.trim().toLowerCase();
    next.removeWhere((p) => p.trim().toLowerCase() == normalized);
    if (value) {
      next.add(id.trim());
    }
    _persistAndSyncAllowlist(current.copyWith(allowlistedPackages: next));
  }

  /// Returns an error message, or null when the sender was added.
  String? addSender(String raw) {
    final trimmed = raw.trim();
    final compact = trimmed.replaceAll(RegExp(r"[\s\-]"), "");
    final isPkMobile = RegExp(r"^(?:\+?92|0)3[0-9]{9}$").hasMatch(compact);
    final isShortcode = RegExp(r"^[A-Za-z0-9\-]{3,11}$").hasMatch(trimmed);
    if (!isPkMobile && !isShortcode) {
      return "Enter a bank ID (e.g. 8558, Meezan) or 03XXXXXXXXX number";
    }
    final id = isPkMobile
        ? (compact.startsWith("+92")
            ? "0${compact.substring(3)}"
            : (compact.startsWith("92") ? "0${compact.substring(2)}" : compact))
        : trimmed;
    if (state.smsSenders.any((e) => e.id.toLowerCase() == id.toLowerCase())) {
      return 'That sender is already in your list';
    }
    final current = _currentDomainSettings;
    final next = <String>[...current.allowlistedSenders, id];
    _persistAndSyncAllowlist(current.copyWith(allowlistedSenders: next));
    return null;
  }

  Future<void> requestAndroidSmsAccess() async {
    await ref.read(financialCaptureBridgeProvider).requestSmsPermission();
    ref.invalidate(capturePermissionStatusProvider);
  }

  Future<void> openAndroidNotificationAccess() async {
    await ref
        .read(financialCaptureBridgeProvider)
        .openNotificationListenerSettings();
    ref.invalidate(capturePermissionStatusProvider);
  }

  void setAppLock(bool value) {
    final current = _currentDomainSettings;
    unawaited(
      ref
          .read(transactionRepositoryProvider)
          .updateSettings(current.copyWith(biometricLockEnabled: value)),
    );
  }

  Future<void> setStoreRawText(bool value) async {
    final current = _currentDomainSettings;
    await ref.read(transactionRepositoryProvider).updateSettings(
          current.copyWith(storeRawText: value),
        );
    state = state.copyWith(storeRawText: value);
  }

  Future<void> setBudgetAlertPrefsJson(String value) async {
    final current = _currentDomainSettings;
    await ref.read(transactionRepositoryProvider).updateSettings(
          current.copyWith(budgetAlertPrefsJson: value),
        );
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

enum AllowlistKind { smsSenders, bankingApps }

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Settings tab: profile, Strict Allowlist, security & privacy, delete data.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _openManager(BuildContext context, AllowlistKind kind) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AllowlistManagerScreen(kind: kind),
      ),
    );
  }

  Future<void> _showPhotoSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final c = sheetContext.hc;
        final s = sheetContext.ts;
        Widget option(IconData icon, String label, String message) {
          return ListTile(
            leading: Icon(icon, color: c.primary),
            title: Text(label, style: s.labelL),
            onTap: () {
              Navigator.of(sheetContext).pop();
              _toast(context, message);
            },
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Text('Update profile photo', style: s.titleL),
                ),
                option(Icons.photo_camera_rounded, 'Take a photo',
                    'Camera opens here once photo picking is connected.'),
                option(Icons.photo_library_rounded, 'Choose from gallery',
                    'Gallery opens here once photo picking is connected.'),
                option(Icons.delete_outline_rounded, 'Remove photo',
                    'Profile photo removed.'),
              ],
            ),
          ),
        );
      },
    );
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
                'In plain language',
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
                label: const Text('Read the full document'),
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _toast(context, 'The full document opens here once its link is connected.');
                },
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

  Future<void> _showBudgetAlertSheet(BuildContext context, WidgetRef ref) async {
    final raw = ref.read(appSettingsStreamProvider).asData?.value.budgetAlertPrefsJson ?? '{}';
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
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Budget alerts', style: context.ts.titleM),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Notify at 80% of budget'),
                value: at80,
                onChanged: (value) {
                  setSheetState(() => at80 = value);
                  unawaited(ref.read(settingsProvider.notifier).setBudgetAlertPrefsJson(
                    jsonEncode(<String, bool>{'at80': at80, 'at100': at100}),
                  ));
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Notify at 100% of budget'),
                value: at100,
                onChanged: (value) {
                  setSheetState(() => at100 = value);
                  unawaited(ref.read(settingsProvider.notifier).setBudgetAlertPrefsJson(
                    jsonEncode(<String, bool>{'at80': at80, 'at100': at100}),
                  ));
                },
              ),
            ]),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hc;
    final s = context.ts;
    final state = ref.watch(settingsProvider);
    final persistedSettings = ref.watch(appSettingsStreamProvider).asData?.value ?? const AppSettings();
    final notifier = ref.read(settingsProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text('Settings', style: s.headline),
        const SizedBox(height: 16),
        HisaabCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => _showPhotoSheet(context),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: c.primary,
                        backgroundImage: (persistedSettings.photoUrl?.isNotEmpty ?? false)
                            ? NetworkImage(persistedSettings.photoUrl!)
                            : null,
                        child: (persistedSettings.photoUrl?.isNotEmpty ?? false)
                            ? null
                            : Text((persistedSettings.displayName.trim().isEmpty ? 'G' : persistedSettings.displayName.trim().substring(0, 1).toUpperCase()), style: s.amount.copyWith(fontSize: 28, color: c.onPrimary)),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: c.card,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.border),
                          ),
                          child: Icon(
                            Icons.photo_camera_rounded,
                            size: 13,
                            color: c.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(persistedSettings.displayName.trim().isEmpty ? 'Guest' : persistedSettings.displayName.trim(), style: s.titleM),
                    const SizedBox(height: 2),
                    Text(
                      persistedSettings.email,
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => _showPhotoSheet(context),
                      child: Text(
                        'Tap avatar to update photo',
                        style: s.labelM.copyWith(fontSize: 12, color: c.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Strict allowlist', style: s.titleM),
        const SizedBox(height: 2),
        Text(
          'Hisaab reads only the senders and apps you switch on.',
          style: s.caption.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: 12),
        _AllowlistGroup(
          title: 'Allowed Bank SMS Senders',
          icon: Icons.sms_rounded,
          countLabel: '${state.allowedSenders} of ${state.smsSenders.length} allowed',
          entries: state.smsSenders,
          onToggle: notifier.toggleSender,
          onOpen: () => _openManager(context, AllowlistKind.smsSenders),
        ),
        const SizedBox(height: 12),
        _AllowlistGroup(
          title: 'Allowed Banking Apps',
          icon: Icons.phone_android_rounded,
          countLabel: '${state.allowedApps} of ${state.bankingApps.length} allowed',
          entries: state.bankingApps,
          onToggle: notifier.toggleApp,
          onOpen: () => _openManager(context, AllowlistKind.bankingApps),
        ),
        const SizedBox(height: 24),
        Text('Android capture permissions', style: s.titleM),
        const SizedBox(height: 12),
        Consumer(
          builder: (context, innerRef, _) {
            final perms = innerRef
                .watch(capturePermissionStatusProvider)
                .asData
                ?.value;
            final smsOk = perms?.smsGranted ?? false;
            final notifOk = perms?.notificationListenerEnabled ?? false;
            return HisaabCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.mark_email_read_rounded,
                    title: 'Bank SMS Permission',
                    subtitle: smsOk
                        ? 'Granted (strict sender allowlist active)'
                        : 'Tap to grant RECEIVE_SMS on Android',
                    trailing: Icon(
                      smsOk ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                      color: smsOk ? c.primary : c.textMuted,
                    ),
                    onTap: () => unawaited(notifier.requestAndroidSmsAccess()),
                  ),
                  Divider(color: c.border),
                  _SettingTile(
                    icon: Icons.notifications_active_rounded,
                    title: 'Notification Listener Access',
                    subtitle: notifOk
                        ? 'Enabled for allowlisted banking apps'
                        : 'Open Android Notification Access settings',
                    trailing: Icon(
                      notifOk ? Icons.check_circle_rounded : Icons.open_in_new_rounded,
                      color: notifOk ? c.primary : c.textMuted,
                    ),
                    onTap: () => unawaited(notifier.openAndroidNotificationAccess()),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Text('Security & privacy', style: s.titleM),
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
                  onChanged: notifier.setAppLock,
                ),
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
                title: 'Store raw SMS/notification text locally',
                subtitle: 'Off by default. Raw text never leaves this device.',
                trailing: Switch(
                  value: persistedSettings.storeRawText,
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
                    'Hisaab reads only the bank SMS senders and banking apps you switch on.',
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
        const SizedBox(height: 20),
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
          for (final entry in entries) ...[
            Divider(color: c.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.title, style: s.labelM),
                        Text(
                          entry.subtitle,
                          style: s.caption.copyWith(color: c.textMuted),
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

/// Full-screen manager for the Strict Allowlist (SMS senders or banking apps).
class AllowlistManagerScreen extends ConsumerStatefulWidget {
  const AllowlistManagerScreen({super.key, required this.kind});

  final AllowlistKind kind;

  @override
  ConsumerState<AllowlistManagerScreen> createState() =>
      _AllowlistManagerScreenState();
}

class _AllowlistManagerScreenState
    extends ConsumerState<AllowlistManagerScreen> {
  final TextEditingController _newSender = TextEditingController();
  String? _error;

  bool get _isSms => widget.kind == AllowlistKind.smsSenders;

  @override
  void dispose() {
    _newSender.dispose();
    super.dispose();
  }

  void _add() {
    final error = ref.read(settingsProvider.notifier).addSender(_newSender.text);
    setState(() => _error = error);
    if (error == null) {
      _newSender.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final entries = _isSms ? state.smsSenders : state.bankingApps;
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
                      _isSms ? 'Allowed Bank SMS Senders' : 'Allowed Banking Apps',
                      style: s.titleL,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 0, 16),
                child: Text(
                  _isSms
                      ? 'Hisaab reads SMS only from the sender IDs you switch on. $allowed of ${entries.length} allowed.'
                      : 'Hisaab reads notifications only from the banking apps you switch on. $allowed of ${entries.length} allowed.',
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
                              Switch(
                                value: entries[i].enabled,
                                onChanged: (value) => _isSms
                                    ? notifier.toggleSender(entries[i].id, value)
                                    : notifier.toggleApp(entries[i].id, value),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_isSms) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 24, 0, 0),
                  child: Text('Add a sender ID', style: s.titleM),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 2, 0, 10),
                  child: Text(
                    'The sender ID is the name shown at the top of a bank SMS, such as MeezanBank or 8558.',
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
                          controller: _newSender,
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
                            prefixIcon: const Icon(Icons.sms_rounded, size: 20),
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
              ] else
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 0, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_rounded, size: 16, color: c.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Apps that are not in this list are never read. Notification access can be removed at any time in Android settings.',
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
