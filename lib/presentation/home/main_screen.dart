import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/auth_controller.dart';
import '../budgets/budgets_screen.dart';
import '../common/hisaab_widgets.dart';
import '../dashboard/dashboard_screen.dart';
import '../settings/settings_screen.dart';
import '../transactions/transactions_screen.dart';
import '../transactions/transactions_view_model.dart';

/// Selected bottom-navigation tab (0 Home, 1 Transactions, 2 Budgets, 3 Settings).
class MainTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final mainTabIndexProvider =
    NotifierProvider<MainTabNotifier, int>(MainTabNotifier.new);

/// HOOK: Connect to Riverpod provider.
/// Replace with a provider that counts transactions flagged "Needs Review"
/// in SQLite so the Transactions tab badge stays live.
final reviewCountProvider = Provider<int>((ref) => ref.watch(needsReviewCountProvider));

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
                    BudgetsScreen(),
                    SettingsScreen(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const _HisaabNavBar(),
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
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              // HOOK: Connect to Riverpod provider (open profile / update photo)
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile and photo can be updated in Settings.'),
                ),
              );
            },
            child: Container(
              width: 44,
              height: 44,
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
  const _HisaabNavBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hc;
    final index = ref.watch(mainTabIndexProvider);
    final reviewCount = ref.watch(reviewCountProvider);

    Widget withBadge(IconData icon) {
      return Badge(
        label: Text('$reviewCount'),
        isLabelVisible: reviewCount > 0,
        backgroundColor: c.critical,
        textColor: Colors.white,
        child: Icon(icon),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(HisaabRadius.nav),
        ),
        border: context.isDarkMode
            ? Border(top: BorderSide(color: c.border))
            : null,
        boxShadow: HisaabShadows.nav,
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (value) =>
              ref.read(mainTabIndexProvider.notifier).select(value),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: withBadge(Icons.format_list_bulleted_rounded),
              selectedIcon: withBadge(Icons.format_list_bulleted_rounded),
              label: 'Transactions',
            ),
            const NavigationDestination(
              icon: Icon(Icons.pie_chart_outline_rounded),
              selectedIcon: Icon(Icons.pie_chart_rounded),
              label: 'Budgets',
            ),
            const NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}