import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/data/local/app_database.dart';
import 'package:hisaab/data/providers/database_providers.dart';
import 'package:hisaab/data/services/auth_controller.dart';
import 'package:hisaab/data/services/google_auth_gateway.dart';

void main() {
  late AppDatabase database;
  late FakeGoogleAuthGateway gateway;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    gateway = FakeGoogleAuthGateway();
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(database),
      googleAuthGatewayProvider.overrideWithValue(gateway),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  test('Google profile persists and sign-out clears authenticated state', () async {
    final controller = container.read(authControllerProvider.notifier);
    await controller.signInWithGoogle();

    final signedIn = await container
        .read(transactionRepositoryProvider)
        .watchSettings()
        .first;
    expect(signedIn.isAuthenticated, isTrue);
    expect(signedIn.displayName, 'Suleman Shahzad');
    expect(signedIn.email, 'suleman@hisaab.app');
    expect(signedIn.photoUrl, 'https://example.com/avatar.png');

    await controller.signOut();
    final signedOut = await container
        .read(transactionRepositoryProvider)
        .watchSettings()
        .first;
    expect(signedOut.isAuthenticated, isFalse);
    expect(gateway.signedIn, isFalse);
  });

  test('Google gateway errors are surfaced and busy state is cleared', () async {
    gateway.throwOnSignIn = HisaabAuthException('Sign in unavailable');
    final controller = container.read(authControllerProvider.notifier);

    await expectLater(controller.signInWithGoogle(),
        throwsA(isA<HisaabAuthException>()));
    expect(container.read(authControllerProvider).busy, isFalse);
  });
}
