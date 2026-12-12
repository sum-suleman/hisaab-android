import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/auth_controller.dart';
import '../../data/services/financial_capture_bridge.dart';
import '../analytics/analytics_screen.dart';
import '../common/hisaab_widgets.dart';
import '../dashboard/dashboard_screen.dart';
import '../settings/settings_screen.dart';
import '../transactions/transactions_screen.dart';
import '../transactions/transactions_view_model.dart';
import '../transactions/widgets/add_transaction_sheet.dart';

/// Selected bottom-navigation tab (0 Home, 1 Transactions, 2 Budgets, 3 Settings).
class MainTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final mainTabIndexProvider = NotifierProvider<MainTabNotifier, int>(
  MainTabNotifier.new,
);

/// HOOK: Connect to Riverpod provider.
/// Replace with a provider that counts transactions flagged "Needs Review"
/// in SQLite so the Transactions tab badge stays live.
final reviewCountProvider = Provider<int>(
  (ref) => ref.watch(needsReviewCountProvider),
);

/// Header data for the top bar.
@immutable
class ProfileViewModel {
  const ProfileViewModel({required this.displayName, required this.greeting});

  final String displayName;
  final String greeting;

  String get initial =>
      displayName.isEmpty ? '?' : displayName.substring(0, 1).toUpperCase();
}

/// HOOK: Connect to Riverpod provider (signed-in user profile).
final profileViewModelProvider = Provider<ProfileViewModel>((ref) {
  final auth = ref.watch(authControllerProvider);
  return ProfileViewModel(
    displayName: auth.displayName,
    greeting: 'Assalam-o-Alaikum,',
  );
});

/// Signed-in shell: top bar (Home only) + 4 tabs + Material 3 NavigationBar.
class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(mainTabIndexProvider);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (index == 0) const _HomeTopBar(),
              Expanded(
                child: IndexedStack(
                  index: index,
                  children: [
                    DashboardScreen(),
                    TransactionsScreen(),
                    AnalyticsBudgetsScreen(),
                    SettingsScreen(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _HisaabNavBar(
        onQuickAdd: () => _openQuickAdd(context, ref),
      ),
    );
  }

  void _openQuickAdd(BuildContext context, WidgetRef ref) {
    showAddTransactionSheet(
      context,
      onSave: (input) {
        final now = DateTime.now();
        ref
            .read(transactionsProvider.notifier)
            .add(
              TransactionItem(
                id: 'tx-${now.microsecondsSinceEpoch}',
                shopName: input.shopName,
                itemName: input.itemName,
                source: TransactionSource.manual,
                amount: -input.amount,
                dateTime: DateTime(
                  input.date.year,
                  input.date.month,
                  input.date.day,
                  now.hour,
                  now.minute,
                ),
                category: input.category,
              ),
            );
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Expense saved')));
      },
    );
  }
}

class _HomeTopBar extends ConsumerWidget {
  const _HomeTopBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hc;
    final s = context.ts;
    final profile = ref.watch(profileViewModelProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => ref.read(mainTabIndexProvider.notifier).select(3),
            child: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                profile.initial,
                style: s.titleM.copyWith(color: c.onPrimary),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.greeting,
                  style: s.caption.copyWith(color: c.textMuted),
                ),
                Text(profile.displayName, style: s.titleL),
              ],
            ),
          ),
          Material(
            color: c.chip,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () async {
                final scan = await ref
                    .read(financialCaptureBridgeProvider)
                    .scanRecentSmsInbox();
                ref.invalidate(capturePermissionStatusProvider);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        'Scanned ${scan.scanned} SMS • Imported ${scan.imported} new transfers',
                      ),
                    ),
                  );
              },
              child: Tooltip(
                message: 'Sync SMS & Notifications',
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.sync_rounded, size: 22, color: c.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: c.chip,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => showExportSheet(context),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.download_rounded, size: 22, color: c.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HisaabNavBar extends ConsumerWidget {
  const _HisaabNavBar({required this.onQuickAdd});

  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hc;
    final index = ref.watch(mainTabIndexProvider);
    final reviewCount = ref.watch(reviewCountProvider);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(HisaabRadius.chip),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: c.card.withValues(
                  alpha: context.isDarkMode ? 0.92 : 0.88,
                ),
                borderRadius: BorderRadius.circular(HisaabRadius.chip),
                border: Border.all(color: c.border.withValues(alpha: 0.8)),
                boxShadow: HisaabShadows.nav,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _DockDestination(
                      label: 'Home',
                      icon: Icons.home_rounded,
                      selected: index == 0,
                      onTap: () => _select(context, ref, 0),
                    ),
                  ),
                  Expanded(
                    child: _DockDestination(
                      label: 'Ledger',
                      icon: Icons.receipt_long_rounded,
                      selected: index == 1,
                      badge: reviewCount,
                      onTap: () => _select(context, ref, 1),
                    ),
                  ),
                  SizedBox(
                    width: 58,
                    child: Semantics(
                      button: true,
                      label: 'Add transaction',
                      child: Material(
                        color: c.primary,
                        shape: const CircleBorder(),
                        elevation: 4,
                        shadowColor: c.primary.withValues(alpha: 0.3),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            onQuickAdd();
                          },
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: Icon(
                              Icons.add_rounded,
                              color: c.onPrimary,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _DockDestination(
                      label: 'Insights',
                      icon: Icons.insights_rounded,
                      selected: index == 2,
                      onTap: () => _select(context, ref, 2),
                    ),
                  ),
                  Expanded(
                    child: _DockDestination(
                      label: 'Settings',
                      icon: Icons.tune_rounded,
                      selected: index == 3,
                      onTap: () => _select(context, ref, 3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _select(BuildContext context, WidgetRef ref, int value) {
    HapticFeedback.lightImpact();
    ref.read(mainTabIndexProvider.notifier).select(value);
  }
}

class _DockDestination extends StatelessWidget {
  const _DockDestination({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              label: Text('$badge'),
              isLabelVisible: badge > 0,
              backgroundColor: c.critical,
              child: Icon(
                icon,
                size: 21,
                color: selected ? c.primary : c.textMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              style: s.overline.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? c.primary : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
