import 'dart:async';

import 'package:drift/drift.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/app_transaction.dart';
import '../../domain/models/category_budget.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/models/merchant_alias.dart';
import '../../domain/models/transaction_source.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../local/app_database.dart';

/// SQLite-backed implementation of [TransactionRepository] using Drift.
class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<AppTransaction>> watchAllTransactions() {
    final query = _db.select(_db.transactions)
      ..orderBy([
        (t) => OrderingTerm.desc(t.occurredAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch().map((rows) => rows.map(_mapTransaction).toList());
  }

  @override
  Stream<List<AppTransaction>> watchNeedsReviewTransactions() {
    final query = _db.select(_db.transactions)
      ..where((t) => t.needsReview.equals(true))
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    return query.watch().map((rows) => rows.map(_mapTransaction).toList());
  }

  @override
  Stream<Map<String, MerchantAlias>> watchMerchantAliases() {
    return _db.select(_db.merchantAliases).watch().map((rows) {
      final map = <String, MerchantAlias>{};
      for (final row in rows) {
        final alias = _mapAlias(row);
        map[alias.rawMerchant] = alias;
      }
      return map;
    });
  }

  @override
  Stream<List<CategoryBudget>> watchCategoryBudgets() {
    return _db
        .select(_db.categoryBudgets)
        .watch()
        .map((rows) => rows.map(_mapBudget).toList());
  }

  @override
  Stream<AppSettings> watchSettings() {
    final query = _db.select(_db.appPreferences)..where((p) => p.id.equals(1));
    return query.watchSingleOrNull().map((row) {
      if (row == null) return const AppSettings();
      return _mapSettings(row);
    });
  }

  @override
  Future<List<AppTransaction>> getAllTransactions() async {
    final query = _db.select(_db.transactions)
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    final rows = await query.get();
    return rows.map(_mapTransaction).toList();
  }

  @override
  Future<void> upsertTransaction(AppTransaction transaction) async {
    await _db
        .into(_db.transactions)
        .insertOnConflictUpdate(_toTransactionCompanion(transaction));
  }

  @override
  Future<bool> insertCapturedTransactionIfNew(
    AppTransaction transaction,
  ) async {
    return _db.transaction(() async {
      final hash = transaction.rawMessageHash?.trim();
      if (hash != null && hash.isNotEmpty) {
        final duplicate =
            await (_db.select(_db.transactions)
                  ..where((t) => t.rawMessageHash.equals(hash))
                  ..limit(1))
                .getSingleOrNull();
        if (duplicate != null) {
          return false;
        }
      }

      // Smart cross-channel deduplication: if both an SMS and a push
      // notification arrive for the same transfer (same amount & direction
      // within a 10-minute window), keep the first one and skip the duplicate.
      if (transaction.source != TransactionSource.manual) {
        final windowStart = transaction.dateTime.subtract(
          const Duration(minutes: 10),
        );
        final windowEnd = transaction.dateTime.add(const Duration(minutes: 10));
        final nearby =
            await (_db.select(_db.transactions)..where(
                  (t) =>
                      t.source
                          .equals(TransactionSource.manual.storageKey)
                          .not() &
                      t.occurredAt.isBiggerOrEqualValue(windowStart) &
                      t.occurredAt.isSmallerOrEqualValue(windowEnd),
                ))
                .get();
        final isNearDuplicate = nearby.any(
          (row) => (row.amount - transaction.amount).abs() < 0.01,
        );
        if (isNearDuplicate) {
          return false;
        }
      }

      var resolved = transaction;
      final rawMerchant = transaction.rawMerchant;
      if (rawMerchant != null && rawMerchant.trim().isNotEmpty) {
        final normalizedKey = MerchantAlias.normalizeKey(rawMerchant);
        final aliasRow =
            await (_db.select(_db.merchantAliases)
                  ..where((a) => a.rawMerchant.equals(normalizedKey))
                  ..limit(1))
                .getSingleOrNull();

        if (aliasRow != null) {
          final alias = _mapAlias(aliasRow);
          final resolvedItem =
              (resolved.itemName == 'Unlabeled Item' &&
                  alias.defaultItemName != null &&
                  alias.defaultItemName!.trim().isNotEmpty)
              ? alias.defaultItemName!.trim()
              : resolved.itemName;

          resolved = resolved.copyWith(
            shopName: alias.aliasName,
            itemName: resolvedItem,
            category: alias.category,
            needsReview: false,
            confidenceScore: 1.0,
          );
        }
      }

      await _db
          .into(_db.transactions)
          .insertOnConflictUpdate(_toTransactionCompanion(resolved));
      return true;
    });
  }

  @override
  Future<void> reviewTransaction({
    required String id,
    required String shopName,
    required String itemName,
    required ExpenseCategory category,
    required bool savePermanentAlias,
  }) async {
    await _db.transaction(() async {
      final existing =
          await (_db.select(_db.transactions)
                ..where((t) => t.id.equals(id))
                ..limit(1))
              .getSingleOrNull();
      if (existing == null) return;

      final now = DateTime.now();
      final cleanShop = shopName.trim();
      final cleanItem = itemName.trim().isEmpty
          ? 'Unlabeled Item'
          : itemName.trim();

      await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          shopName: Value(cleanShop),
          itemName: Value(cleanItem),
          category: Value(category.storageKey),
          needsReview: const Value(false),
          confidenceScore: const Value(1.0),
          updatedAt: Value(now),
        ),
      );

      final rawMerchant = existing.rawMerchant;
      if (savePermanentAlias &&
          rawMerchant != null &&
          rawMerchant.trim().isNotEmpty) {
        final normalizedKey = MerchantAlias.normalizeKey(rawMerchant);

        await _db
            .into(_db.merchantAliases)
            .insertOnConflictUpdate(
              MerchantAliasesCompanion(
                rawMerchant: Value(normalizedKey),
                aliasName: Value(cleanShop),
                defaultItemName: Value(
                  cleanItem == 'Unlabeled Item' ? null : cleanItem,
                ),
                category: Value(category.storageKey),
                updatedAt: Value(now),
              ),
            );

        final pendingRows = await (_db.select(
          _db.transactions,
        )..where((t) => t.needsReview.equals(true))).get();

        for (final row in pendingRows) {
          if (row.id == id) continue;
          final rowRaw = row.rawMerchant;
          if (rowRaw != null &&
              MerchantAlias.normalizeKey(rowRaw) == normalizedKey) {
            await (_db.update(
              _db.transactions,
            )..where((t) => t.id.equals(row.id))).write(
              TransactionsCompanion(
                shopName: Value(cleanShop),
                category: Value(category.storageKey),
                needsReview: const Value(false),
                confidenceScore: const Value(1.0),
                updatedAt: Value(now),
              ),
            );
          }
        }
      }
    });
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<void> saveMerchantAlias(MerchantAlias alias) async {
    final normalizedKey = MerchantAlias.normalizeKey(alias.rawMerchant);
    await _db
        .into(_db.merchantAliases)
        .insertOnConflictUpdate(
          MerchantAliasesCompanion(
            rawMerchant: Value(normalizedKey),
            aliasName: Value(alias.aliasName.trim()),
            defaultItemName: Value(alias.defaultItemName?.trim()),
            category: Value(alias.category.storageKey),
            updatedAt: Value(alias.updatedAt),
          ),
        );
  }

  @override
  Future<void> deleteMerchantAlias(String rawMerchant) async {
    final normalizedKey = MerchantAlias.normalizeKey(rawMerchant);
    await (_db.delete(
      _db.merchantAliases,
    )..where((a) => a.rawMerchant.equals(normalizedKey))).go();
  }

  @override
  Future<void> saveCategoryBudget(CategoryBudget budget) async {
    await _db
        .into(_db.categoryBudgets)
        .insertOnConflictUpdate(
          CategoryBudgetsCompanion(
            category: Value(budget.category.storageKey),
            monthlyLimit: Value(budget.monthlyLimit),
            isFixedBill: Value(budget.isFixedBill),
            updatedAt: Value(budget.updatedAt),
          ),
        );
  }

  @override
  Future<void> updateSettings(AppSettings settings) async {
    await _db
        .into(_db.appPreferences)
        .insertOnConflictUpdate(
          AppPreferencesCompanion(
            id: const Value(1),
            monthlyBudget: Value(settings.monthlyBudget),
            fixedBills: Value(settings.fixedBills),
            biometricLockEnabled: Value(settings.biometricLockEnabled),
            smsCaptureEnabled: Value(settings.smsCaptureEnabled),
            notificationCaptureEnabled: Value(
              settings.notificationCaptureEnabled,
            ),
            onboardingCompleted: Value(settings.onboardingCompleted),
            allowlistedSendersJson: Value(settings.encodeSendersJson()),
            allowlistedPackagesJson: Value(settings.encodePackagesJson()),
            displayName: Value(settings.displayName),
            email: Value(settings.email),
            photoUrl: Value(settings.photoUrl),
            authProvider: Value(settings.authProvider),
            isAuthenticated: Value(settings.isAuthenticated),
            storeRawText: Value(settings.storeRawText),
            passwordHash: Value(settings.passwordHash),
            pendingOtp: Value(settings.pendingOtp),
            emailVerified: Value(settings.emailVerified),
            budgetAlertPrefsJson: Value(settings.budgetAlertPrefsJson),
          ),
        );
  }

  @override
  Future<void> seedInitialDataIfEmpty() async {
    await _db.transaction(() async {
      final existingPrefs =
          await (_db.select(_db.appPreferences)
                ..where((p) => p.id.equals(1))
                ..limit(1))
              .getSingleOrNull();

      if (existingPrefs != null) return;

      const defaults = AppSettings();
      await updateSettings(defaults);

      final now = DateTime.now();
      DateTime at(int daysAgo, int hour, int minute) =>
          DateTime(now.year, now.month, now.day - daysAgo, hour, minute);

      final defaultBudgets = <CategoryBudget>[
        CategoryBudget(
          category: ExpenseCategory.food,
          monthlyLimit: 20000,
          updatedAt: now,
        ),
        CategoryBudget(
          category: ExpenseCategory.transport,
          monthlyLimit: 10000,
          updatedAt: now,
        ),
        CategoryBudget(
          category: ExpenseCategory.bills,
          monthlyLimit: 15000,
          isFixedBill: true,
          updatedAt: now,
        ),
        CategoryBudget(
          category: ExpenseCategory.shopping,
          monthlyLimit: 12000,
          updatedAt: now,
        ),
        CategoryBudget(
          category: ExpenseCategory.health,
          monthlyLimit: 8000,
          updatedAt: now,
        ),
        CategoryBudget(
          category: ExpenseCategory.education,
          monthlyLimit: 10000,
          updatedAt: now,
        ),
      ];

      for (final budget in defaultBudgets) {
        await saveCategoryBudget(budget);
      }

      final sampleTransactions = <AppTransaction>[
        AppTransaction(
          id: 'tx-1001',
          shopName: 'Al-Fatah',
          itemName: 'Monthly Groceries',
          amount: -6450,
          source: TransactionSource.notification,
          sourceDetail: 'SadaPay',
          category: ExpenseCategory.food,
          dateTime: at(0, 14, 14),
          createdAt: now,
          updatedAt: now,
        ),
        AppTransaction(
          id: 'tx-1002',
          shopName: 'POS 88321 LHR',
          itemName: 'Unlabeled Item',
          rawMerchant: 'POS 88321 LHR',
          amount: -2300,
          source: TransactionSource.sms,
          sourceDetail: 'Meezan',
          category: ExpenseCategory.shopping,
          dateTime: at(0, 13, 42),
          needsReview: true,
          confidenceScore: 0.45,
          createdAt: now,
          updatedAt: now,
        ),
        AppTransaction(
          id: 'tx-1003',
          shopName: 'PSO Gulberg',
          itemName: 'Bike Fuel',
          rawMerchant: 'PSO GULBERG LHR',
          amount: -1500,
          source: TransactionSource.sms,
          sourceDetail: 'HBL',
          category: ExpenseCategory.transport,
          dateTime: at(0, 9, 5),
          confidenceScore: 0.92,
          createdAt: now,
          updatedAt: now,
        ),
        AppTransaction(
          id: 'tx-1004',
          shopName: 'Salary · Techlogix',
          itemName: 'Monthly Salary',
          rawMerchant: 'IBFT CR TECHLOGIX',
          amount: 85000,
          source: TransactionSource.sms,
          sourceDetail: '8558',
          category: ExpenseCategory.income,
          dateTime: at(1, 16, 30),
          confidenceScore: 0.98,
          createdAt: now,
          updatedAt: now,
        ),
        AppTransaction(
          id: 'tx-1005',
          shopName: 'K-Electric',
          itemName: 'Electricity Bill',
          amount: -8200,
          source: TransactionSource.notification,
          sourceDetail: 'JazzCash',
          category: ExpenseCategory.bills,
          dateTime: at(1, 11, 10),
          confidenceScore: 0.96,
          createdAt: now,
          updatedAt: now,
        ),
        AppTransaction(
          id: 'tx-1006',
          shopName: 'Foodpanda',
          itemName: 'Dinner Order',
          amount: -1150,
          source: TransactionSource.notification,
          sourceDetail: 'NayaPay',
          category: ExpenseCategory.food,
          dateTime: at(1, 21, 5),
          confidenceScore: 0.97,
          createdAt: now,
          updatedAt: now,
        ),
        AppTransaction(
          id: 'tx-1007',
          shopName: 'Khaadi MM Alam',
          itemName: 'Eid shopping',
          amount: -1250,
          source: TransactionSource.manual,
          category: ExpenseCategory.shopping,
          dateTime: at(3, 18, 20),
          createdAt: now,
          updatedAt: now,
        ),
        AppTransaction(
          id: 'tx-1008',
          shopName: 'Urdu Bazar Books',
          itemName: 'Course Books',
          amount: -2800,
          source: TransactionSource.manual,
          category: ExpenseCategory.education,
          dateTime: at(4, 12, 0),
          createdAt: now,
          updatedAt: now,
        ),
      ];

      for (final tx in sampleTransactions) {
        await upsertTransaction(tx);
      }
    });
  }

  @override
  Future<void> clearAllData() async {
    await _db.transaction(() async {
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.merchantAliases).go();
      await _db.delete(_db.categoryBudgets).go();
      await _db.delete(_db.appPreferences).go();
      await updateSettings(const AppSettings());
    });
  }

  AppTransaction _mapTransaction(TransactionRow row) {
    return AppTransaction(
      id: row.id,
      shopName: row.shopName,
      itemName: row.itemName,
      rawMerchant: row.rawMerchant,
      amount: row.amount,
      source: TransactionSource.fromStorageKey(row.source),
      sourceDetail: row.sourceDetail,
      category: ExpenseCategory.fromStorageKey(row.category),
      dateTime: row.occurredAt,
      needsReview: row.needsReview,
      confidenceScore: row.confidenceScore,
      rawMessageHash: row.rawMessageHash,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  TransactionsCompanion _toTransactionCompanion(AppTransaction tx) {
    return TransactionsCompanion(
      id: Value(tx.id),
      shopName: Value(tx.shopName),
      itemName: Value(tx.itemName),
      rawMerchant: Value(tx.rawMerchant),
      amount: Value(tx.amount),
      source: Value(tx.source.storageKey),
      sourceDetail: Value(tx.sourceDetail),
      category: Value(tx.category.storageKey),
      occurredAt: Value(tx.dateTime),
      needsReview: Value(tx.needsReview),
      confidenceScore: Value(tx.confidenceScore),
      rawMessageHash: Value(tx.rawMessageHash),
      createdAt: Value(tx.createdAt),
      updatedAt: Value(tx.updatedAt),
    );
  }

  MerchantAlias _mapAlias(MerchantAliasRow row) {
    return MerchantAlias(
      rawMerchant: row.rawMerchant,
      aliasName: row.aliasName,
      defaultItemName: row.defaultItemName,
      category: ExpenseCategory.fromStorageKey(row.category),
      updatedAt: row.updatedAt,
    );
  }

  CategoryBudget _mapBudget(CategoryBudgetRow row) {
    return CategoryBudget(
      category: ExpenseCategory.fromStorageKey(row.category),
      monthlyLimit: row.monthlyLimit,
      isFixedBill: row.isFixedBill,
      updatedAt: row.updatedAt,
    );
  }

  AppSettings _mapSettings(AppPreferenceRow row) {
    return AppSettings(
      monthlyBudget: row.monthlyBudget,
      fixedBills: row.fixedBills,
      biometricLockEnabled: row.biometricLockEnabled,
      smsCaptureEnabled: row.smsCaptureEnabled,
      notificationCaptureEnabled: row.notificationCaptureEnabled,
      onboardingCompleted: row.onboardingCompleted,
      allowlistedSenders: AppSettings.decodeStringList(
        row.allowlistedSendersJson,
        AppSettings.defaultAllowlistedSenders,
      ),
      allowlistedPackages: AppSettings.normalizeAllowlistedPackages(
        AppSettings.decodeStringList(
          row.allowlistedPackagesJson,
          AppSettings.defaultAllowlistedPackages,
        ),
      ),
      displayName: row.displayName,
      email: row.email,
      photoUrl: row.photoUrl,
      authProvider: row.authProvider,
      isAuthenticated: row.isAuthenticated,
      storeRawText: row.storeRawText,
      passwordHash: row.passwordHash,
      pendingOtp: row.pendingOtp,
      emailVerified: row.emailVerified,
      budgetAlertPrefsJson: row.budgetAlertPrefsJson,
    );
  }
}
