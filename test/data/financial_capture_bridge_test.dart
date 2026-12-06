import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/core/theme/app_theme.dart';
import 'package:hisaab/data/local/app_database.dart';
import 'package:hisaab/data/repositories/drift_transaction_repository.dart';
import 'package:hisaab/data/services/app_lock_service.dart';
import 'package:hisaab/data/services/financial_capture_bridge.dart';
import 'package:hisaab/domain/models/expense_category.dart';
import 'package:hisaab/domain/models/merchant_alias.dart';
import 'package:hisaab/presentation/auth/biometric_lock_screen.dart';

class _FakeBiometricAuth implements BiometricAuthenticator {
  _FakeBiometricAuth({required this.supported, required this.shouldSucceed});

  final bool supported;
  final bool shouldSucceed;

  @override
  Future<bool> isDeviceSupported() async => supported;

  @override
  Future<bool> authenticate({required String localizedReason}) async =>
      shouldSucceed;
}

void main() {
  test('capture bridge enforces allowlist, deduplicates, and applies saved alias', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftTransactionRepository(db);
    final bridge = FinancialCaptureBridge(repository: repo);

    final now = DateTime(2026, 12, 6, 18, 30);

    // 1. Non-allowlisted sender is rejected
    final rejected = await bridge.ingestRawEventMap({
      'source': 'sms',
      'sender': '03001234567',
      'body': 'Rs. 1,500 spent at Al-Fatah',
      'receivedAtMillis': now.millisecondsSinceEpoch,
    });
    expect(rejected, isFalse);

    // 2. Allowlisted Meezan SMS is parsed & saved
    final accepted = await bridge.ingestRawEventMap({
      'source': 'sms',
      'sender': '8558',
      'body': 'PKR 4,250.00 debited from A/C at Al-Fatah Gulberg. Avail Bal PKR 50,000',
      'receivedAtMillis': now.millisecondsSinceEpoch,
    });
    expect(accepted, isTrue);

    // 3. Duplicate delivery of same SMS is skipped via FNV-1a hash
    final duplicate = await bridge.ingestRawEventMap({
      'source': 'sms',
      'sender': '8558',
      'body': 'PKR 4,250.00 debited from A/C at Al-Fatah Gulberg. Avail Bal PKR 50,000',
      'receivedAtMillis': now.millisecondsSinceEpoch,
    });
    expect(duplicate, isFalse);

    // 4. Permanent merchant alias auto-resolves future cryptic POS notifications
    await repo.saveMerchantAlias(
      MerchantAlias(
        rawMerchant: 'POS 984122 LAHORE',
        aliasName: 'Espresso Gulberg',
        defaultItemName: 'Cappuccino',
        category: ExpenseCategory.food,
        updatedAt: now,
      ),
    );

    final aliased = await bridge.ingestRawEventMap({
      'source': 'notification',
      'packageName': 'com.sadapay.app',
      'title': 'SadaPay',
      'body': 'You spent Rs. 950 at POS 984122 LAHORE',
      'receivedAtMillis': now.add(const Duration(minutes: 10)).millisecondsSinceEpoch,
    });
    expect(aliased, isTrue);

    final all = await repo.getAllTransactions();
    expect(all.length, 2);
    final espressoTx = all.firstWhere((t) => t.shopName == 'Espresso Gulberg');
    expect(espressoTx.itemName, 'Cappuccino');
    expect(espressoTx.needsReview, isFalse);
  });

  testWidgets('BiometricLockScreen unlocks via AppLockController on valid auth', (tester) async {
    var unlocked = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          biometricAuthenticatorProvider.overrideWithValue(
            _FakeBiometricAuth(supported: true, shouldSucceed: true),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: BiometricLockScreen(onUnlocked: () => unlocked = true),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(unlocked, isTrue);
  });
}
