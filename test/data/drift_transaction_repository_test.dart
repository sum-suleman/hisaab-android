import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/data/local/app_database.dart';
import 'package:hisaab/data/repositories/drift_transaction_repository.dart';
import 'package:hisaab/domain/models/expense_category.dart';
import 'package:hisaab/domain/models/transaction_source.dart';
import 'package:hisaab/domain/services/pakistani_bank_parser.dart';

void main() {
  late AppDatabase db;
  late DriftTransactionRepository repo;
  const parser = PakistaniBankParser();

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftTransactionRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('deduplicates repeated alerts within the same 5-minute window', () async {
    final t0 = DateTime(2026, 12, 6, 13, 42);
    final alert = RawFinancialAlert(
      source: TransactionSource.sms,
      sender: 'Meezan',
      body: 'PKR 2,300.00 debited from A/C at POS 88321 LHR.',
      receivedAt: t0,
    );

    final parsed = parser.parse(alert)!;
    final firstInserted = await repo.insertCapturedTransactionIfNew(parsed);
    final secondInserted = await repo.insertCapturedTransactionIfNew(parsed);

    expect(firstInserted, isTrue);
    expect(secondInserted, isFalse);

    final all = await repo.getAllTransactions();
    expect(all.length, 1);
  });

  test('permanent shop alias retroactively updates pending rows and auto-resolves future captures', () async {
    final firstAlert = RawFinancialAlert(
      source: TransactionSource.sms,
      sender: 'Meezan',
      body: 'PKR 2,300.00 debited from A/C at POS 88321 LHR.',
      receivedAt: DateTime(2026, 12, 5, 10, 0),
    );
    final secondAlert = RawFinancialAlert(
      source: TransactionSource.sms,
      sender: 'Meezan',
      body: 'PKR 1,450.00 debited from A/C at POS 88321 LHR.',
      receivedAt: DateTime(2026, 12, 6, 11, 0),
    );

    final tx1 = parser.parse(firstAlert)!;
    final tx2 = parser.parse(secondAlert)!;
    await repo.insertCapturedTransactionIfNew(tx1);
    await repo.insertCapturedTransactionIfNew(tx2);

    // User reviews tx1 and permanently names "POS 88321 LHR" -> "Jalal Sons"
    await repo.reviewTransaction(
      id: tx1.id,
      shopName: 'Jalal Sons',
      itemName: 'Bakery & Snacks',
      category: ExpenseCategory.food,
      savePermanentAlias: true,
    );

    final afterReview = await repo.getAllTransactions();
    expect(afterReview.every((t) => !t.needsReview), isTrue);
    expect(afterReview.every((t) => t.shopName == 'Jalal Sons'), isTrue);
    expect(afterReview.every((t) => t.category == ExpenseCategory.food), isTrue);

    // Future alert with the same POS code is auto-resolved immediately on insert
    final futureAlert = RawFinancialAlert(
      source: TransactionSource.sms,
      sender: 'Meezan',
      body: 'PKR 950.00 debited from A/C at POS 88321 LHR.',
      receivedAt: DateTime(2026, 12, 7, 18, 30),
    );
    final tx3 = parser.parse(futureAlert)!;
    await repo.insertCapturedTransactionIfNew(tx3);

    final latest = (await repo.getAllTransactions()).first;
    expect(latest.shopName, 'Jalal Sons');
    expect(latest.category, ExpenseCategory.food);
    expect(latest.needsReview, isFalse);
  });
}
