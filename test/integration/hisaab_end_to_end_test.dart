import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/data/local/app_database.dart';
import 'package:hisaab/data/providers/database_providers.dart';
import 'package:hisaab/data/repositories/drift_transaction_repository.dart';
import 'package:hisaab/data/services/app_lock_service.dart';
import 'package:hisaab/data/services/google_auth_gateway.dart';
import 'package:hisaab/domain/models/app_settings.dart';
import 'package:hisaab/main.dart';

class _SuccessBiometricAuth implements BiometricAuthenticator {
  @override
  Future<bool> isDeviceSupported() async => true;

  @override
  Future<bool> authenticate({required String localizedReason}) async => true;
}

Future<void> _flushDbAsync(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
}

void main() {
  testWidgets('First-run onboarding -> privacy disclosure -> auth -> dashboard flow',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          googleAuthGatewayProvider.overrideWithValue(FakeGoogleAuthGateway()),
        ],
        child: const HisaabApp(),
      ),
    );
    await _flushDbAsync(tester);
    await tester.pumpAndSettle();

    // 1. Starts on Onboarding
    expect(find.text('Automatic capture'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // 2. Advances to Google Play Prominent Privacy Disclosure
    expect(find.text('Your privacy comes first'), findsOneWidget);
    await tester.tap(find.text('Continue & Choose My Banks'));
    await tester.pumpAndSettle();

    // 3. Advances to AuthScreen and signs in with Google
    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.tap(find.text('Continue with Google'));
    await tester.pump(const Duration(milliseconds: 800));
    await _flushDbAsync(tester);
    await tester.pumpAndSettle();

    // 4. Reaches MainScreen Dashboard & persists onboardingCompleted
    expect(find.text('Safe to Spend Today'), findsOneWidget);
    final saved = await tester.runAsync(() async {
      final repo = DriftTransactionRepository(db);
      return repo.watchSettings().first;
    });
    expect(saved?.onboardingCompleted, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('Returning user with biometric lock enabled unlocks into MainScreen',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.runAsync(() async {
      final repo = DriftTransactionRepository(db);
      await repo.seedInitialDataIfEmpty();
      await repo.updateSettings(
        const AppSettings(
          onboardingCompleted: true,
          biometricLockEnabled: true,
          isAuthenticated: true,
        ),
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          googleAuthGatewayProvider.overrideWithValue(FakeGoogleAuthGateway()),
          biometricAuthenticatorProvider
              .overrideWithValue(_SuccessBiometricAuth()),
        ],
        child: const HisaabApp(),
      ),
    );
    await _flushDbAsync(tester);
    await tester.pump(const Duration(milliseconds: 100));
    await _flushDbAsync(tester);
    await tester.pumpAndSettle();

    expect(find.text('Safe to Spend Today'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
