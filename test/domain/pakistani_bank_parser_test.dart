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

    test('rejects non-allowlisted notification packages', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.notification,
        packageName: 'com.whatsapp',
        title: 'Friend',
        body: 'Sent you Rs. 2,500 on SadaPay',
        receivedAt: sampleTime,
      );

      expect(parser.parse(alert, settings: settings), isNull);
    });

    test('ignores OTP and declined messages from allowlisted banks', () {
      final otpAlert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '8558',
        body: 'Your Meezan Bank OTP for PKR 12,500 transaction is 491028. Do not share.',
        receivedAt: sampleTime,
      );

      final declinedAlert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: 'HBL',
        body: 'Your HBL Debit Card transaction of Rs. 4,200 at Khaadi was declined due to insufficient balance.',
        receivedAt: sampleTime,
      );

      expect(parser.parse(otpAlert, settings: settings), isNull);
      expect(parser.parse(declinedAlert, settings: settings), isNull);
    });
  });

  group('PakistaniBankParser transaction extraction', () {
    test('parses cryptic Meezan POS SMS and flags needsReview = true', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: 'Meezan',
        body: 'PKR 2,300.00 debited from A/C **4412 at POS 88321 LHR on 06-Dec-2026. Avail Bal: PKR 54,200.00',
        receivedAt: sampleTime,
      );

      final tx = parser.parse(alert, settings: settings);
      expect(tx, isNotNull);
      expect(tx!.amount, -2300.0);
      expect(tx.source, TransactionSource.sms);
      expect(tx.sourceDetail, 'Meezan');
      expect(tx.rawMerchant, 'POS 88321 LHR');
      expect(tx.shopName, 'POS 88321 LHR');
      expect(tx.itemName, 'Unlabeled Item');
      expect(tx.needsReview, isTrue);
    });

    test('parses HBL PSO fuel alert into Transport without review flag', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.sms,
        sender: 'HBL',
        body: 'Rs. 1,500 spent on your HBL Card at PSO GULBERG LHR. Avail Bal Rs. 28,900.',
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

    test('parses SadaPay notification at Al-Fatah into Food', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.notification,
        packageName: 'com.sadapay.app',
        title: 'SadaPay',
        body: 'You spent Rs. 6,450 at Al-Fatah.',
        receivedAt: sampleTime,
      );

      final tx = parser.parse(alert, settings: settings);
      expect(tx, isNotNull);
      expect(tx!.amount, -6450.0);
      expect(tx.source, TransactionSource.notification);
      expect(tx.sourceDetail, 'SadaPay');
      expect(tx.shopName, 'Al-Fatah');
      expect(tx.category, ExpenseCategory.food);
      expect(tx.needsReview, isFalse);
    });

    test('parses JazzCash K-Electric payment into Bills', () {
      final alert = RawFinancialAlert(
        source: TransactionSource.notification,
        packageName: 'com.techlogix.mobilinkcustomer',
        title: 'JazzCash',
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
        sender: '8558',
        body: 'PKR 85,000.00 credited to your A/C via IBFT CR TECHLOGIX on 05-Dec-2026.',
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
