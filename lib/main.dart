import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'data/providers/database_providers.dart';
import 'data/services/app_lock_service.dart';
import 'data/services/auth_controller.dart';
import 'data/services/financial_capture_bridge.dart';
import 'domain/models/app_settings.dart';
import 'presentation/auth/auth_screen.dart';
import 'presentation/auth/biometric_lock_screen.dart';
import 'presentation/common/hisaab_logo.dart';
import 'presentation/common/hisaab_widgets.dart';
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

/// Seeds DB first if empty, then reads persisted preferences once at launch.
final launchSettingsProvider = FutureProvider<AppSettings>((ref) async {
  await ref.watch(databaseInitProvider.future);
  return ref.watch(transactionRepositoryProvider).watchSettings().first;
});

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void setMode(ThemeMode mode) => state = mode;
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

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
      home: const _ProductionLaunchShell(),
    );
  }
}

enum _LaunchStage { loading, onboarding, disclosure, auth, lock, app }

class _ProductionLaunchShell extends ConsumerStatefulWidget {
  const _ProductionLaunchShell();

  @override
  ConsumerState<_ProductionLaunchShell> createState() =>
      _ProductionLaunchShellState();
}

class _ProductionLaunchShellState
    extends ConsumerState<_ProductionLaunchShell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(financialCaptureBridgeProvider).drainQueuedEvents());
    }
  }
  _LaunchStage _stage = _LaunchStage.loading;
  bool _initializedFromDb = false;
  AppSettings _cachedSettings = const AppSettings();

  void _resolveInitialStage(AppSettings settings) {
    if (_initializedFromDb) return;
    _initializedFromDb = true;
    _cachedSettings = settings;

    if (!settings.onboardingCompleted) {
      _stage = _LaunchStage.onboarding;
      return;
    }
    final unlocked = ref.read(appLockControllerProvider).isUnlocked;
    if (!settings.isAuthenticated) {
      _stage = _LaunchStage.auth;
    } else if (settings.biometricLockEnabled && !unlocked) {
      _stage = _LaunchStage.lock;
    } else {
      _stage = _LaunchStage.app;
    }
  }

  void _completeOnboarding({required bool enableCapture}) {
    final repo = ref.read(transactionRepositoryProvider);
    final updated = _cachedSettings.copyWith(
      onboardingCompleted: true,
      smsCaptureEnabled: enableCapture,
      notificationCaptureEnabled: enableCapture,
    );
    _cachedSettings = updated;

    unawaited(repo.updateSettings(updated));
    if (enableCapture) {
      unawaited(ref.read(financialCaptureBridgeProvider).syncAllowlists(updated));
    }
    setState(() => _stage = _LaunchStage.auth);
  }

  void _onAuthenticated() {
    final unlocked = ref.read(appLockControllerProvider).isUnlocked;
    setState(() {
      _stage = (_cachedSettings.biometricLockEnabled && !unlocked)
          ? _LaunchStage.lock
          : _LaunchStage.app;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(launchSettingsProvider);
    final auth = ref.watch(authControllerProvider);
    if (_initializedFromDb && _stage == _LaunchStage.app && !auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _stage = _LaunchStage.auth);
      });
    }

    if (!_initializedFromDb && settingsAsync.hasValue) {
      _resolveInitialStage(settingsAsync.requireValue);
    }

    final Widget screen = switch (_stage) {
      _LaunchStage.loading => const Scaffold(
          body: AmbientBackground(
            child: Center(child: HisaabLogoMark(size: 56, glow: true)),
          ),
        ),
      _LaunchStage.onboarding => OnboardingScreen(
          onFinished: () => setState(() => _stage = _LaunchStage.disclosure),
        ),
      _LaunchStage.disclosure => PrivacyDisclosureScreen(
          onContinue: () => _completeOnboarding(enableCapture: true),
          onNotNow: () => _completeOnboarding(enableCapture: false),
        ),
      _LaunchStage.auth => AuthScreen(onAuthenticated: _onAuthenticated),
      _LaunchStage.lock => BiometricLockScreen(
          onUnlocked: () => setState(() => _stage = _LaunchStage.app),
        ),
      _LaunchStage.app => const MainScreen(),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: KeyedSubtree(
        key: ValueKey<_LaunchStage>(_stage),
        child: screen,
      ),
    );
  }
}
