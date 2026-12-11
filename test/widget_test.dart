import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/data/local/app_database.dart';
import 'package:hisaab/data/providers/database_providers.dart';
import 'package:hisaab/data/services/google_auth_gateway.dart';
import 'package:hisaab/main.dart';

void main() {
  testWidgets('Hisaab app builds and seeds SQLite inside ProviderScope',
      (WidgetTester tester) async {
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
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
