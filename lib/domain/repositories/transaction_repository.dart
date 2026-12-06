import 'dart:async';

import '../models/app_settings.dart';
import '../models/app_transaction.dart';
import '../models/category_budget.dart';
import '../models/expense_category.dart';
import '../models/merchant_alias.dart';

/// Clean Architecture persistence contract for Hisaab.
abstract class TransactionRepository {
  Stream<List<AppTransaction>> watchAllTransactions();

  Stream<List<AppTransaction>> watchNeedsReviewTransactions();

  Stream<Map<String, MerchantAlias>> watchMerchantAliases();

  Stream<List<CategoryBudget>> watchCategoryBudgets();

  Stream<AppSettings> watchSettings();

  Future<List<AppTransaction>> getAllTransactions();

  /// Inserts or replaces a transaction directly (used for manual entries).
  Future<void> upsertTransaction(AppTransaction transaction);

  /// Inserts a captured SMS/notification transaction if its [rawMessageHash]
  /// has not already been recorded, automatically applying any saved
  /// [MerchantAlias] matching [AppTransaction.rawMerchant].
  /// Returns `true` when inserted, `false` when skipped as a duplicate.
  Future<bool> insertCapturedTransactionIfNew(AppTransaction transaction);

  /// Confirms or edits a transaction from the Review sheet.
  /// When [savePermanentAlias] is true and the row has a `rawMerchant`, saves
  /// the permanent alias and retroactively updates all other `needsReview`
  /// transactions sharing that same `rawMerchant`.
  Future<void> reviewTransaction({
    required String id,
    required String shopName,
    required String itemName,
    required ExpenseCategory category,
    required bool savePermanentAlias,
  });

  Future<void> deleteTransaction(String id);

  Future<void> saveMerchantAlias(MerchantAlias alias);

  Future<void> deleteMerchantAlias(String rawMerchant);

  Future<void> saveCategoryBudget(CategoryBudget budget);

  Future<void> updateSettings(AppSettings settings);

  /// Populates realistic Pakistani sample records only if the database is empty.
  Future<void> seedInitialDataIfEmpty();

  /// Wipes all transactions, aliases, budgets, and preferences from SQLite.
  Future<void> clearAllData();
}
