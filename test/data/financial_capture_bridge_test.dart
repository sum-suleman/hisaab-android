import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  test(
    'capture bridge enforces SMS allowlist, deduplicates, ignores notifications, and applies saved alias',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftTransactionRepository(db);
      final bridge = FinancialCaptureBridge(repository: repo);

      final now = DateTime(2026, 12, 6, 18, 30);

      // 1. Non-allowlisted SMS sender is rejected
      final rejected = await bridge.ingestRawEventMap({
        'source': 'sms',
        'sender': '03001234567',
        'body': 'Rs. 1,500 spent at Al-Fatah',
        'receivedAtMillis': now.millisecondsSinceEpoch,
      });
      expect(rejected, isFalse);

      // 2. Notification events are ignored (SMS-only capture)
      final ignoredNotif = await bridge.ingestRawEventMap({
        'source': 'notification',
        'packageName': 'com.sadapay.app',
        'title': 'SadaPay',
        'body': 'You spent Rs. 1,500 at Al-Fatah',
        'receivedAtMillis': now.millisecondsSinceEpoch,
      });
      expect(ignoredNotif, isFalse);

      // 3. Allowlisted Meezan Bank SMS (8079) is parsed & saved
      final accepted = await bridge.ingestRawEventMap({
        'source': 'sms',
        'sender': '8079',
        'body':
            'PKR 4,250.00 debited from A/C at Al-Fatah Gulberg. Avail Bal PKR 50,000',
        'receivedAtMillis': now.millisecondsSinceEpoch,
      });
      expect(accepted, isTrue);

      // 4. Duplicate delivery of same SMS is skipped via FNV-1a hash
      final duplicate = await bridge.ingestRawEventMap({
        'source': 'sms',
        'sender': '8079',
        'body':
            'PKR 4,250.00 debited from A/C at Al-Fatah Gulberg. Avail Bal PKR 50,000',
        'receivedAtMillis': now.millisecondsSinceEpoch,
      });
      expect(duplicate, isFalse);

      // 5. Permanent merchant alias auto-resolves future cryptic POS SMS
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
        'source': 'sms',
        'sender': '8025',
        'body': 'PKR 950.00 spent on Mashreq Card at POS 984122 LAHORE',
        'receivedAtMillis': now
            .add(const Duration(minutes: 10))
            .millisecondsSinceEpoch,
      });
      expect(aliased, isTrue);

      final all = await repo.getAllTransactions();
      expect(all.length, 2);
      final espressoTx = all.firstWhere(
        (t) => t.shopName == 'Espresso Gulberg',
      );
      expect(espressoTx.itemName, 'Cappuccino');
      expect(espressoTx.sourceDetail, 'Mashreq');
      expect(espressoTx.needsReview, isFalse);
    },
  );

  testWidgets(
    'BiometricLockScreen unlocks via AppLockController on valid auth',
    (tester) async {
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
    },
  );

  test(
    'queued bank SMS payloads persist, update diagnostics, and filter OTPs',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftTransactionRepository(db);
      const channel = MethodChannel('com.suleman.hisaab/capture');
      final statuses = <String, String>{};
      final smsEvents = <Map<String, dynamic>>[
        {
          'eventId': 'raqami-credit',
          'source': 'sms',
          'sender': '80040',
          'body': 'PKR 2,000.00 received from Amina Khan via Raast.',
          'receivedAtMillis': DateTime(2026, 12, 12, 12).millisecondsSinceEpoch,
        },
        {
          'eventId': 'mashreq-debit',
          'source': 'sms',
          'sender': '8025',
          'body': 'PKR 1,250.00 transferred to Hamza Ali via Raast.',
          'receivedAtMillis': DateTime(
            2026,
            12,
            12,
            12,
            2,
          ).millisecondsSinceEpoch,
        },
        {
          'eventId': 'meezan-debit',
          'source': 'sms',
          'sender': '8079',
          'body': 'PKR 2,500.00 debited from A/C to Ahmed Raza.',
          'receivedAtMillis': DateTime(
            2026,
            12,
            12,
            12,
            4,
          ).millisecondsSinceEpoch,
        },
        {
          'eventId': 'meezan-otp',
          'source': 'sms',
          'sender': '8079',
          'body': 'Your OTP is 123456. Do not share.',
          'receivedAtMillis': DateTime(
            2026,
            12,
            12,
            12,
            5,
          ).millisecondsSinceEpoch,
        },
      ];

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            switch (call.method) {
              case 'drainQueuedEvents':
                return smsEvents;
              case 'updateCaptureStatus':
                final args = Map<String, dynamic>.from(call.arguments as Map);
                statuses[args['eventId'] as String] = args['status'] as String;
                return true;
              case 'acknowledgeEvents':
                return true;
              default:
                return <String, dynamic>{};
            }
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      final bridge = FinancialCaptureBridge(
        repository: repo,
        methodChannel: channel,
      );
      expect(await bridge.drainQueuedEvents(), 3);

      final saved = await repo.getAllTransactions();
      expect(saved, hasLength(3));
      expect(
        saved.map((tx) => tx.sourceDetail),
        containsAll(['Raqami', 'Mashreq', 'Meezan Bank']),
      );
      expect(statuses['raqami-credit'], 'Imported');
      expect(statuses['mashreq-debit'], 'Imported');
      expect(statuses['meezan-debit'], 'Imported');
      expect(statuses['meezan-otp'], 'Ignored (OTP/Promo)');
    },
  );

  test(
    'drainQueuedEvents parses Pakistani bank SMS alerts, acknowledges IDs, and deduplicates repeats',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftTransactionRepository(db);

      const channel = MethodChannel('com.suleman.hisaab/capture');
      final acknowledgedIds = <String>[];
      final now = DateTime(2026, 12, 11, 15, 0);

      final queuedPayload = <Map<String, dynamic>>[
        {
          'eventId': 'evt-meezan-sms',
          'source': 'sms',
          'sender': 'MeezanBank',
          'body':
              'Rs. 5,000.00 debited from A/C via Raast to Ali Raza. Avail Bal Rs. 45,000',
          'receivedAtMillis': now.millisecondsSinceEpoch,
        },
        // Duplicate SMS arriving 1 minute later -> should dedup
        {
          'eventId': 'evt-meezan-sms-dup',
          'source': 'sms',
          'sender': '8079',
          'body':
              'Rs. 5,000.00 debited from A/C via Raast to Ali Raza. Avail Bal Rs. 45,000',
          'receivedAtMillis': now
              .add(const Duration(minutes: 1))
              .millisecondsSinceEpoch,
        },
        {
          'eventId': 'evt-hbl-sms',
          'source': 'sms',
          'sender': '4250',
          'body': 'PKR 1,250 paid to K-Electric via HBL Mobile',
          'receivedAtMillis': now
              .add(const Duration(minutes: 15))
              .millisecondsSinceEpoch,
        },
        {
          'eventId': 'evt-raqami-sms',
          'source': 'sms',
          'sender': '80040',
          'body': 'You received Rs. 15,000 from Sara Khan via Raast',
          'receivedAtMillis': now
              .add(const Duration(minutes: 30))
              .millisecondsSinceEpoch,
        },
        {
          'eventId': 'evt-jazzcash-sms',
          'source': 'sms',
          'sender': '8558',
          'body': 'Rs. 850 spent at Foodpanda',
          'receivedAtMillis': now
              .add(const Duration(minutes: 45))
              .millisecondsSinceEpoch,
        },
        {
          'eventId': 'evt-easypaisa-sms',
          'source': 'sms',
          'sender': '3737',
          'body': 'Rs. 2,100 paid at PSO Fuel Station',
          'receivedAtMillis': now
              .add(const Duration(minutes: 60))
              .millisecondsSinceEpoch,
        },
      ];

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'drainQueuedEvents') {
              return queuedPayload;
            }
            if (call.method == 'acknowledgeEvents') {
              final args = Map<String, dynamic>.from(call.arguments as Map);
              acknowledgedIds.addAll((args['ids'] as List).cast<String>());
              return true;
            }
            return true;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      final bridge = FinancialCaptureBridge(
        repository: repo,
        methodChannel: channel,
      );

      final inserted = await bridge.drainQueuedEvents();
      expect(inserted, 5);
      expect(acknowledgedIds, hasLength(6));

      final all = await repo.getAllTransactions();
      expect(all, hasLength(5));
      expect(all.where((t) => t.roundedAmount == -5000), hasLength(1));
      expect(
        all.any((t) => t.roundedAmount == 15000 && t.sourceDetail == 'Raqami'),
        isTrue,
      );
    },
  );
}
