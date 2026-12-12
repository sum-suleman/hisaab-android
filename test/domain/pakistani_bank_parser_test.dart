import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/domain/models/app_settings.dart';
import 'package:hisaab/domain/models/expense_category.dart';
import 'package:hisaab/domain/models/transaction_source.dart';
import 'package:hisaab/domain/services/pakistani_bank_parser.dart';

void main() {
  const parser = PakistaniBankParser();
  const settings = AppSettings();
  final sampleTime = DateTime(2026, 12, 6, 14, 15);

  group('PakistaniBankParser allowlist & noise filtering', () {
    test('rejects non-allowlisted SMS senders', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '+923001234567',
        body: 'Rs. 5,000 spent at Al-Fatah on 06-Dec-2026.',
        receivedAt: sampleTime,
      );

      expect(parser.parse(alert, settings: settings), isNull);
    });

    test('ignores notification events because capture is SMS-only', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.notification,
        packageName: 'com.sadapay.app',
        title: 'SadaPay',
        body: 'Sent you Rs. 2,500 on SadaPay',
        receivedAt: sampleTime,
      );

      expect(parser.parse(alert, settings: settings), isNull);
    });

    test('ignores OTP and declined messages from allowlisted banks', () {
      final otpAlert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '8079',
        body:
            'Your Meezan Bank OTP for PKR 12,500 transaction is 491028. Do not share.',
        receivedAt: sampleTime,
      );

      final declinedAlert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '4250',
        body:
            'Your HBL Debit Card transaction of Rs. 4,200 at Khaadi was declined due to insufficient balance.',
        receivedAt: sampleTime,
      );

      expect(parser.parse(otpAlert, settings: settings), isNull);
      expect(parser.parse(declinedAlert, settings: settings), isNull);
    });
  });

  group('PakistaniBankParser transaction extraction', () {
    test('maps verified Pakistani bank SMS sender IDs to canonical names', () {
      final cases =
          <
            ({
              String sender,
              String body,
              double amount,
              String sourceDetail,
              String merchant,
            })
          >[
            (
              sender: '8079',
              body: 'Card payment Rs. 2,300 at PSO Gulberg.',
              amount: -2300,
              sourceDetail: 'Meezan Bank',
              merchant: 'PSO Gulberg',
            ),
            (
              sender: '80040',
              body:
                  'Money received: You received PKR 12,500 from Sara Khan via Raast.',
              amount: 12500,
              sourceDetail: 'Raqami',
              merchant: 'Sara Khan',
            ),
            (
              sender: '8025',
              body: 'You spent Rs. 1,450 at Khaadi Lahore.',
              amount: -1450,
              sourceDetail: 'Mashreq',
              merchant: 'Khaadi Lahore',
            ),
            (
              sender: '4250',
              body: 'Rs. 1,500 spent at PSO GULBERG LHR.',
              amount: -1500,
              sourceDetail: 'HBL',
              merchant: 'PSO GULBERG LHR',
            ),
            (
              sender: '8558',
              body: 'Rs. 850 paid to Daraz.',
              amount: -850,
              sourceDetail: 'JazzCash',
              merchant: 'Daraz',
            ),
            (
              sender: '3737',
              body: 'Rs. 8,200 paid to K-Electric via Easypaisa.',
              amount: -8200,
              sourceDetail: 'EasyPaisa',
              merchant: 'K-Electric',
            ),
          ];

      for (final sample in cases) {
        final parsed = parser.parse(
          RawFinancialAlert(
            source: TransactionSource.sms,
            sender: sample.sender,
            body: sample.body,
            receivedAt: sampleTime,
          ),
          settings: settings,
        );
        expect(parsed, isNotNull, reason: sample.sender);
        expect(parsed!.amount, sample.amount, reason: sample.body);
        expect(parsed.sourceDetail, sample.sourceDetail);
        expect(parsed.rawMerchant, sample.merchant);
      }
    });

    test(
      'parses common Pakistani currency spellings and Raast transfer counterparties',
      () {
        final cases = <({String body, double amount, String merchant})>[
          (
            body: 'Rs.1,250.00 debited at Daraz',
            amount: -1250,
            merchant: 'Daraz',
          ),
          (
            body: 'PKR 500 received from SULEMAN via Raast',
            amount: 500,
            merchant: 'SULEMAN',
          ),
          (
            body: 'Rs 25,000/- sent to MUHAMMAD ALI via Raast',
            amount: -25000,
            merchant: 'MUHAMMAD ALI',
          ),
          (body: 'PKR. 700 credited from HBL', amount: 700, merchant: 'HBL'),
        ];
        for (final sample in cases) {
          final tx = parser.parse(
            RawFinancialAlert(
              source: TransactionSource.sms,
              sender: '8079',
              body: sample.body,
              receivedAt: sampleTime,
            ),
            settings: settings,
          );
          expect(tx, isNotNull, reason: sample.body);
          expect(tx!.amount, sample.amount, reason: sample.body);
          expect(tx.rawMerchant, sample.merchant, reason: sample.body);
        }
      },
    );

    test('ignores bare PIN and promotional loan messages', () {
      for (final body in [
        'Your transaction PIN is 1234. Do not share. Rs 500',
        'Get an instant loan of Rs 50,000. Apply now',
      ]) {
        expect(
          parser.parse(
            RawFinancialAlert(
              source: TransactionSource.sms,
              sender: '8079',
              body: body,
              receivedAt: sampleTime,
            ),
            settings: settings,
          ),
          isNull,
        );
      }
    });

    test('parses cryptic Meezan POS SMS and flags needsReview = true', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: 'Meezan',
        body:
            'PKR 2,300.00 debited from A/C **4412 at POS 88321 LHR on 06-Dec-2026. Avail Bal: PKR 54,200.00',
        receivedAt: sampleTime,
      );

      final tx = parser.parse(alert, settings: settings);
      expect(tx, isNotNull);
      expect(tx!.amount, -2300.0);
      expect(tx.source, TransactionSource.sms);
      expect(tx.sourceDetail, 'Meezan Bank');
      expect(tx.rawMerchant, 'POS 88321 LHR');
      expect(tx.shopName, 'POS 88321 LHR');
      expect(tx.itemName, 'Unlabeled Item');
      expect(tx.needsReview, isTrue);
    });

    test('parses HBL PSO fuel alert into Transport without review flag', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '4250',
        body:
            'Rs. 1,500 spent on your HBL Card at PSO GULBERG LHR. Avail Bal Rs. 28,900.',
        receivedAt: sampleTime,
      );

      final tx = parser.parse(alert, settings: settings);
      expect(tx, isNotNull);
      expect(tx!.amount, -1500.0);
      expect(tx.sourceDetail, 'HBL');
      expect(tx.shopName, 'PSO Gulberg');
      expect(tx.category, ExpenseCategory.transport);
      expect(tx.needsReview, isFalse);
    });

    test('parses Mashreq SMS at Al-Fatah into Food', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '8025',
        body: 'You spent Rs. 6,450 at Al-Fatah.',
        receivedAt: sampleTime,
      );

      final tx = parser.parse(alert, settings: settings);
      expect(tx, isNotNull);
      expect(tx!.amount, -6450.0);
      expect(tx.source, TransactionSource.sms);
      expect(tx.sourceDetail, 'Mashreq');
      expect(tx.shopName, 'Al-Fatah');
      expect(tx.category, ExpenseCategory.food);
      expect(tx.needsReview, isFalse);
    });

    test('parses JazzCash K-Electric SMS into Bills', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '8558',
        body: 'Rs. 8,200 paid to K-Electric via JazzCash.',
        receivedAt: sampleTime,
      );

      final tx = parser.parse(alert, settings: settings);
      expect(tx, isNotNull);
      expect(tx!.amount, -8200.0);
      expect(tx.sourceDetail, 'JazzCash');
      expect(tx.shopName, 'K-Electric');
      expect(tx.category, ExpenseCategory.bills);
      expect(tx.needsReview, isFalse);
    });

    test('parses Meezan IBFT salary credit as positive Income', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '8079',
        body:
            'PKR 85,000.00 credited to your A/C via IBFT CR TECHLOGIX on 05-Dec-2026.',
        receivedAt: sampleTime,
      );

      final tx = parser.parse(alert, settings: settings);
      expect(tx, isNotNull);
      expect(tx!.amount, 85000.0);
      expect(tx.isIncome, isTrue);
      expect(tx.shopName, 'Salary · Techlogix');
      expect(tx.category, ExpenseCategory.income);
      expect(tx.needsReview, isFalse);
    });
  });
}
