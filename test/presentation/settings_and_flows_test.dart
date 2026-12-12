import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/core/theme/app_theme.dart';
import 'package:hisaab/data/local/app_database.dart';
import 'package:hisaab/data/providers/database_providers.dart';
import 'package:hisaab/data/repositories/drift_transaction_repository.dart';
import 'package:hisaab/domain/models/app_transaction.dart';
import 'package:hisaab/domain/models/category_budget.dart';
import 'package:hisaab/domain/models/expense_category.dart';
import 'package:hisaab/domain/models/transaction_source.dart' as domain;
import 'package:hisaab/presentation/analytics/analytics_screen.dart';
import 'package:hisaab/presentation/auth/auth_screen.dart';
import 'package:hisaab/presentation/dashboard/dashboard_screen.dart';
import 'package:hisaab/presentation/onboarding/onboarding_screen.dart';
import 'package:hisaab/presentation/settings/settings_screen.dart';

Future<void> _flush(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
  await tester.pump();
}

void main() {
  test('SettingsNotifier toggles SMS senders OFF/ON, persists to Drift, and syncs native allowlist',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftTransactionRepository(db);
    await repo.seedInitialDataIfEmpty();

    const channel = MethodChannel('com.suleman.hisaab/capture');
    final syncedPayloads = <Object?>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'syncAllowlists') {
        syncedPayloads.add(Map<String, dynamic>.from(call.arguments as Map));
      }
      return true;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    // Keep settingsProvider + appSettingsStreamProvider alive and wait for initial emission.
    final sub = container.listen(settingsProvider, (_, _) {});
    addTearDown(sub.close);
    await container.read(appSettingsStreamProvider.future);
    final notifier = container.read(settingsProvider.notifier);

    // Toggle Meezan SMS OFF
    await notifier.toggleSender('Meezan', false);

    final stateAfterOff = container.read(settingsProvider);
    expect(
      stateAfterOff.smsSenders.firstWhere((e) => e.id == 'Meezan').enabled,
      isFalse,
    );

    // Verify native bridge received updated allowlist without Meezan
    expect(syncedPayloads, isNotEmpty);
    final lastSync = syncedPayloads.last as Map;
    expect((lastSync['senders'] as List).contains('Meezan'), isFalse);

    // Verify persistence across a brand new ProviderContainer (app restart)
    final container2 = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container2.dispose);
    final sub2 = container2.listen(settingsProvider, (_, _) {});
    addTearDown(sub2.close);
    await container2.read(appSettingsStreamProvider.future);
    final restored = container2.read(settingsProvider);
    expect(
      restored.smsSenders.firstWhere((e) => e.id == 'Meezan').enabled,
      isFalse,
    );

    // Toggle Meezan back ON and add custom sender
    await container2.read(settingsProvider.notifier).toggleSender('Meezan', true);
    expect(
      container2.read(settingsProvider.notifier).addSender('MyBank99'),
      isNull,
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));

    final updated = await repo.watchSettings().first;
    expect(updated.allowlistedSenders, contains('Meezan'));
    expect(updated.allowlistedSenders, contains('MyBank99'));
  });

  test('Manual transaction create, edit, delete and budget update persist cleanly',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftTransactionRepository(db);

    final now = DateTime(2026, 12, 11, 12, 0);
    final tx = AppTransaction(
      id: 'manual-1',
      shopName: 'Chai Dhaba',
      itemName: 'Evening Tea',
      amount: -350,
      source: domain.TransactionSource.manual,
      category: ExpenseCategory.food,
      dateTime: now,
      createdAt: now,
      updatedAt: now,
    );
    await repo.upsertTransaction(tx);

    var all = await repo.getAllTransactions();
    expect(all, hasLength(1));

    await repo.reviewTransaction(
      id: 'manual-1',
      shopName: 'Quetta Chai',
      itemName: 'Doodh Patti',
      category: ExpenseCategory.food,
      savePermanentAlias: false,
    );
    all = await repo.getAllTransactions();
    expect(all.first.shopName, 'Quetta Chai');
    expect(all.first.itemName, 'Doodh Patti');

    await repo.deleteTransaction('manual-1');
    all = await repo.getAllTransactions();
    expect(all, isEmpty);

    await repo.saveCategoryBudget(
      CategoryBudget(
        category: ExpenseCategory.food,
        monthlyLimit: 35000,
        updatedAt: now,
      ),
    );
    final budgets = await repo.watchCategoryBudgets().first;
    expect(budgets.first.monthlyLimit, 35000);
  });

  testWidgets('Dashboard renders cleanly with 0 transactions (no NaN or chart crash)',
      (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: DashboardScreen()),
        ),
      ),
    );
    await _flush(tester);
    await tester.pumpAndSettle();

    expect(find.text('Safe to Spend Today'), findsOneWidget);
    expect(find.text('By category'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Last 7 days'), 300);
    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });

  testWidgets('Reimagined Analytics, Settings, Onboarding & Auth render with zero overflow at 360dp and 1.3x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.runAsync(() => DriftTransactionRepository(db).seedInitialDataIfEmpty());

    Widget wrap(Widget child) => ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.dark,
            builder: (context, inner) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.3),
              ),
              child: inner!,
            ),
            home: Scaffold(body: child),
          ),
        );

    await tester.pumpWidget(wrap(const AnalyticsBudgetsScreen()));
    await _flush(tester);
    await tester.pumpAndSettle();
    expect(find.text('Insights & Budgets'), findsOneWidget);
    expect(find.text('Cashflow & Spending'), findsOneWidget);

    await tester.pumpWidget(wrap(const SettingsScreen()));
    await _flush(tester);
    await tester.pumpAndSettle();
    expect(find.text('Control & Capture'), findsOneWidget);
    expect(find.text('Backup to Drive'), findsOneWidget);

    await tester.pumpWidget(wrap(OnboardingScreen(onFinished: () {})));
    await tester.pumpAndSettle();
    expect(find.text('Automatic capture'), findsOneWidget);

    await tester.pumpWidget(
      wrap(PrivacyDisclosureScreen(onContinue: () {}, onNotNow: () {})),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your privacy comes first'), findsOneWidget);

    await tester.pumpWidget(wrap(AuthScreen(onAuthenticated: () {})));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
  });
}
