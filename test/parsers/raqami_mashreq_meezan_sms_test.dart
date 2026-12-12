import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/domain/models/app_settings.dart';
import 'package:hisaab/domain/models/expense_category.dart';
import 'package:hisaab/domain/models/transaction_source.dart';
import 'package:hisaab/domain/services/pakistani_bank_parser.dart';

void main() {
  const parser = PakistaniBankParser();

  test('parses Raqami (80040) received SMS payload', () {
    final tx = parser.parse(
      RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '80040',
        body: 'Rs. 70 received from Suleman Shahzad via Raast.',
        receivedAt: DateTime(2026, 12, 12, 13, 55),
      ),
      settings: const AppSettings(smsCaptureEnabled: true),
    );

    expect(tx, isNotNull);
    expect(tx!.amount, 70.0);
    expect(tx.sourceDetail, 'Raqami');
    expect(tx.shopName, 'Suleman Shahzad');
    expect(tx.category, ExpenseCategory.income);
  });

  test('parses Mashreq (8025) card spend SMS payload', () {
    final tx = parser.parse(
      RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '8025',
        body: 'PKR 1,450.00 spent on Mashreq Card at Al-Fatah.',
        receivedAt: DateTime(2026, 12, 12, 13, 54),
      ),
      settings: const AppSettings(smsCaptureEnabled: true),
    );

    expect(tx, isNotNull);
    expect(tx!.amount, -1450.0);
    expect(tx.sourceDetail, 'Mashreq');
    expect(tx.shopName, 'Al-Fatah');
    expect(tx.category, ExpenseCategory.food);
  });

  test('parses Meezan Bank (8079) transfer SMS payload', () {
    final tx = parser.parse(
      RawFinancialAlert(
        source: TransactionSource.sms,
        sender: '8079',
        body: 'PKR 3,200.00 debited from A/C via Raast to Ali Raza.',
        receivedAt: DateTime(2026, 12, 12, 14, 0),
      ),
      settings: const AppSettings(smsCaptureEnabled: true),
    );

    expect(tx, isNotNull);
    expect(tx!.amount, -3200.0);
    expect(tx.sourceDetail, 'Meezan Bank');
    expect(tx.shopName, 'Raast to Ali Raza');
  });
}
