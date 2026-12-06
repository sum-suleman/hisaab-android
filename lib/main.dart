import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'data/providers/database_providers.dart';
import 'data/services/financial_capture_bridge.dart';
import 'presentation/auth/auth_screen.dart';
import 'presentation/auth/biometric_lock_screen.dart';
import 'presentation/common/hisaab_logo.dart';
import 'presentation/home/main_screen.dart';
import 'presentation/onboarding/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: HisaabApp()));
}

/// Seeds initial Pakistani sample data into SQLite once when the DB is empty.
final databaseInitProvider = FutureProvider<void>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  await repo.seedInitialDataIfEmpty();
});

/// Light / Dark switch used by the inspector drawer.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void setMode(ThemeMode mode) => state = mode;
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Screens that can be inspected from the drawer.
enum InspectorPage {
  onboarding('Onboarding (3 slides)', Icons.slideshow_rounded),
  disclosure('Privacy disclosure', Icons.shield_rounded),
  auth('Sign in / Sign up / Reset', Icons.login_rounded),
  lock('Biometric lock', Icons.fingerprint),
  app('Main app', Icons.dashboard_rounded);

  const InspectorPage(this.label, this.icon);

  final String label;
  final IconData icon;
}

class InspectorPageNotifier extends Notifier<InspectorPage> {
  @override
  InspectorPage build() => InspectorPage.onboarding;

  void go(InspectorPage page) => state = page;
}

final inspectorPageProvider =
    NotifierProvider<InspectorPageNotifier, InspectorPage>(
  InspectorPageNotifier.new,
);

class HisaabApp extends ConsumerWidget {
  const HisaabApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(databaseInitProvider);
    ref.watch(financialCaptureBridgeProvider);
    final mode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Hisaab',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      home: const _InspectorShell(),
    );
  }
}

/// Runs the real launch flow (Onboarding → Disclosure → Auth → Lock → App)
/// and lets you jump to any screen from the drawer for design review.
class _InspectorShell extends ConsumerWidget {
  const _InspectorShell();

  Widget _pageFor(InspectorPage page, WidgetRef ref) {
    final go = ref.read(inspectorPageProvider.notifier).go;
    switch (page) {
      case InspectorPage.onboarding:
        return OnboardingScreen(
          onFinished: () => go(InspectorPage.disclosure),
        );
      case InspectorPage.disclosure:
        return PrivacyDisclosureScreen(
          onContinue: () => go(InspectorPage.auth),
          onNotNow: () => go(InspectorPage.auth),
        );
      case InspectorPage.auth:
        return AuthScreen(onAuthenticated: () => go(InspectorPage.lock));
      case InspectorPage.lock:
        return BiometricLockScreen(
          showSimulateUnlock: true,
          onUnlocked: () => go(InspectorPage.app),
        );
      case InspectorPage.app:
        return const MainScreen();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(inspectorPageProvider);

    return Scaffold(
      drawer: const _InspectorDrawer(),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: KeyedSubtree(
                key: ValueKey<InspectorPage>(page),
                child: _pageFor(page, ref),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 120,
            child: Builder(
              builder: (innerContext) {
                final c = innerContext.hc;
                return Material(
                  color: c.primary.withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(14),
                  ),
                  child: InkWell(
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(14),
                    ),
                    onTap: () => Scaffold.of(innerContext).openDrawer(),
                    child: SizedBox(
                      width: 34,
                      height: 44,
                      child: Icon(
                        Icons.tune_rounded,
                        size: 20,
                        color: c.onPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InspectorDrawer extends ConsumerWidget {
  const _InspectorDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hc;
    final s = context.ts;
    final current = ref.watch(inspectorPageProvider);
    final mode = ref.watch(themeModeProvider);

    return Drawer(
      backgroundColor: c.card,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: HisaabLockup(markSize: 40),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'Design inspector',
                style: s.caption.copyWith(color: c.textMuted),
              ),
            ),
            const Divider(),
            for (final page in InspectorPage.values)
              ListTile(
                leading: Icon(page.icon),
                title: Text(page.label, style: s.labelL),
                selected: page == current,
                selectedColor: c.primary,
                selectedTileColor: c.primaryContainer,
                iconColor: c.textMuted,
                onTap: () {
                  ref.read(inspectorPageProvider.notifier).go(page);
                  Navigator.of(context).pop();
                },
              ),
            const Spacer(),
            const Divider(),
            SwitchListTile(
              title: Text('Dark mode', style: s.labelL),
              secondary: const Icon(Icons.dark_mode_rounded),
              value: mode == ThemeMode.dark,
              onChanged: (isDark) => ref
                  .read(themeModeProvider.notifier)
                  .setMode(isDark ? ThemeMode.dark : ThemeMode.light),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
