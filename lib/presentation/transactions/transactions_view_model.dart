import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/providers/database_providers.dart';
import '../../domain/models/app_transaction.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/models/merchant_alias.dart';
import '../../domain/models/transaction_source.dart' as domain;

/// Spending categories (Figma category selector + donut chart legend).
enum TxCategory { food, transport, bills, shopping, health, education, income }

/// Categories the user can pick for an expense.
const List<TxCategory> kExpenseCategories = <TxCategory>[
  TxCategory.food,
  TxCategory.transport,
  TxCategory.bills,
  TxCategory.shopping,
  TxCategory.health,
  TxCategory.education,
];

extension TxCategoryX on TxCategory {
  String get label => switch (this) {
        TxCategory.food => 'Food',
        TxCategory.transport => 'Transport',
        TxCategory.bills => 'Bills',
        TxCategory.shopping => 'Shopping',
        TxCategory.health => 'Health',
        TxCategory.education => 'Education',
        TxCategory.income => 'Income',
      };

  /// Longer name used on Budget cards.
  String get budgetName => switch (this) {
        TxCategory.food => 'Food & Dining',
        TxCategory.transport => 'Transport',
        TxCategory.bills => 'Bills & Utilities',
        TxCategory.shopping => 'Shopping',
        TxCategory.health => 'Health',
        TxCategory.education => 'Education',
        TxCategory.income => 'Income',
      };

  IconData get icon => switch (this) {
        TxCategory.food => Icons.restaurant_rounded,
        TxCategory.transport => Icons.directions_car_rounded,
        TxCategory.bills => Icons.receipt_long_rounded,
        TxCategory.shopping => Icons.shopping_bag_rounded,
        TxCategory.health => Icons.favorite_rounded,
        TxCategory.education => Icons.school_rounded,
        TxCategory.income => Icons.account_balance_wallet_rounded,
      };

  /// Accent colour for avatars and icon tiles. Backgrounds use this colour
  /// at 16% alpha so they work in both Light and Dark themes.
  Color ink(HisaabColors colors) => switch (this) {
        TxCategory.food => colors.primary,
        TxCategory.transport => HisaabChartColors.transportInk,
        TxCategory.bills => HisaabChartColors.billsInk,
        TxCategory.shopping => HisaabChartColors.shopping,
        TxCategory.health => HisaabChartColors.deliveryInk,
        TxCategory.education => HisaabChartColors.education,
        TxCategory.income => colors.income,
      };

  ExpenseCategory toDomain() => switch (this) {
        TxCategory.food => ExpenseCategory.food,
        TxCategory.transport => ExpenseCategory.transport,
        TxCategory.bills => ExpenseCategory.bills,
        TxCategory.shopping => ExpenseCategory.shopping,
        TxCategory.health => ExpenseCategory.health,
        TxCategory.education => ExpenseCategory.education,
        TxCategory.income => ExpenseCategory.income,
      };

  static TxCategory fromDomain(ExpenseCategory category) => switch (category) {
        ExpenseCategory.food => TxCategory.food,
        ExpenseCategory.transport => TxCategory.transport,
        ExpenseCategory.bills => TxCategory.bills,
        ExpenseCategory.shopping => TxCategory.shopping,
        ExpenseCategory.health => TxCategory.health,
        ExpenseCategory.education => TxCategory.education,
        ExpenseCategory.income => TxCategory.income,
      };
}

enum TransactionSource { sms, bankApp, manual }

enum TransactionFilter { all, needsReview, sms, bankApp, manual }

extension TransactionFilterX on TransactionFilter {
  String get label => switch (this) {
        TransactionFilter.all => 'All',
        TransactionFilter.needsReview => 'Needs Review',
        TransactionFilter.sms => 'SMS',
        TransactionFilter.bankApp => 'Bank App',
        TransactionFilter.manual => 'Manual',
      };
}

/// A single transaction row. Amounts are signed: negative = expense.
@immutable
class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.shopName,
    required this.itemName,
    required this.source,
    required this.amount,
    required this.dateTime,
    required this.category,
    this.sourceDetail,
    this.needsReview = false,
    this.rawBankString,
  });

  final String id;
  final String shopName;
  final String itemName;
  final TransactionSource source;

  /// "SadaPay", "Meezan", "HBL", "8558"...
  final String? sourceDetail;

  /// Signed whole rupees (negative = expense, positive = income).
  final int amount;
  final DateTime dateTime;
  final TxCategory category;
  final bool needsReview;

  /// The untouched bank string, e.g. "POS 88321 LHR". Null for manual rows.
  final String? rawBankString;

  bool get isIncome => amount > 0;

  String get sourceLabel => switch (source) {
        TransactionSource.sms =>
          sourceDetail == null ? 'SMS' : 'SMS · $sourceDetail',
        TransactionSource.bankApp =>
          sourceDetail == null ? 'Bank App' : 'Bank App · $sourceDetail',
        TransactionSource.manual => 'Manual',
      };

  factory TransactionItem.fromDomain(AppTransaction tx) {
    return TransactionItem(
      id: tx.id,
      shopName: tx.shopName,
      itemName: tx.itemName,
      source: switch (tx.source) {
        domain.TransactionSource.sms => TransactionSource.sms,
        domain.TransactionSource.notification => TransactionSource.bankApp,
        domain.TransactionSource.manual => TransactionSource.manual,
      },
      sourceDetail: tx.sourceDetail,
      amount: tx.roundedAmount,
      dateTime: tx.dateTime,
      category: TxCategoryX.fromDomain(tx.category),
      needsReview: tx.needsReview,
      rawBankString: tx.rawMerchant,
    );
  }

  AppTransaction toDomain() {
    final now = DateTime.now();
    return AppTransaction(
      id: id,
      shopName: shopName,
      itemName: itemName,
      rawMerchant: rawBankString,
      amount: amount.toDouble(),
      source: switch (source) {
        TransactionSource.sms => domain.TransactionSource.sms,
        TransactionSource.bankApp => domain.TransactionSource.notification,
        TransactionSource.manual => domain.TransactionSource.manual,
      },
      sourceDetail: sourceDetail,
      category: category.toDomain(),
      dateTime: dateTime,
      needsReview: needsReview,
      confidenceScore: needsReview ? 0.5 : 1.0,
      createdAt: now,
      updatedAt: now,
    );
  }

  TransactionItem copyWith({
    String? shopName,
    String? itemName,
    TxCategory? category,
    bool? needsReview,
  }) {
    return TransactionItem(
      id: id,
      shopName: shopName ?? this.shopName,
      itemName: itemName ?? this.itemName,
      source: source,
      sourceDetail: sourceDetail,
      amount: amount,
      dateTime: dateTime,
      category: category ?? this.category,
      needsReview: needsReview ?? this.needsReview,
      rawBankString: rawBankString,
    );
  }
}

/// A permanent "this bank string is always this shop" rule.
@immutable
class ShopAlias {
  const ShopAlias({
    required this.rawString,
    required this.shopName,
    required this.category,
  });

  final String rawString;
  final String shopName;
  final TxCategory category;
}

/// "Today", "Yesterday" or "Fri, 28 Nov".
String transactionDayLabel(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final today = DateTime.utc(reference.year, reference.month, reference.day);
  final day = DateTime.utc(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  return DateFormat('EEE, d MMM').format(date);
}

final _transactionsStreamProvider =
    StreamProvider<List<AppTransaction>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAllTransactions();
});

class TransactionsNotifier extends Notifier<List<TransactionItem>> {
  @override
  List<TransactionItem> build() {
    final asyncRows = ref.watch(_transactionsStreamProvider);
    final rows = asyncRows.asData?.value ?? const <AppTransaction>[];
    final items = rows.map(TransactionItem.fromDomain).toList();
    items.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return items;
  }

  void add(TransactionItem item) {
    unawaited(
      ref.read(transactionRepositoryProvider).upsertTransaction(item.toDomain()),
    );
  }

  Future<void> delete(String id) {
    return ref.read(transactionRepositoryProvider).deleteTransaction(id);
  }

  /// Applies a review in SQLite. With [permanentlyName] every other
  /// low-confidence row sharing the same raw merchant is updated atomically.
  void applyReview({
    required String id,
    required String shopName,
    required String itemName,
    required TxCategory category,
    required bool permanentlyName,
  }) {
    unawaited(
      ref.read(transactionRepositoryProvider).reviewTransaction(
            id: id,
            shopName: shopName,
            itemName: itemName,
            category: category.toDomain(),
            savePermanentAlias: permanentlyName,
          ),
    );
  }
}

final transactionsProvider =
    NotifierProvider<TransactionsNotifier, List<TransactionItem>>(
  TransactionsNotifier.new,
);

final _merchantAliasesStreamProvider =
    StreamProvider<Map<String, MerchantAlias>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchMerchantAliases();
});

class ShopAliasesNotifier extends Notifier<Map<String, ShopAlias>> {
  @override
  Map<String, ShopAlias> build() {
    final asyncAliases = ref.watch(_merchantAliasesStreamProvider);
    final domainMap =
        asyncAliases.asData?.value ?? const <String, MerchantAlias>{};
    return domainMap.map(
      (key, value) => MapEntry(
        key,
        ShopAlias(
          rawString: value.rawMerchant,
          shopName: value.aliasName,
          category: TxCategoryX.fromDomain(value.category),
        ),
      ),
    );
  }

  void save(ShopAlias alias) {
    unawaited(
      ref.read(transactionRepositoryProvider).saveMerchantAlias(
            MerchantAlias(
              rawMerchant: alias.rawString,
              aliasName: alias.shopName,
              category: alias.category.toDomain(),
              updatedAt: DateTime.now(),
            ),
          ),
    );
  }
}

final shopAliasesProvider =
    NotifierProvider<ShopAliasesNotifier, Map<String, ShopAlias>>(
  ShopAliasesNotifier.new,
);

class TransactionFilterNotifier extends Notifier<TransactionFilter> {
  @override
  TransactionFilter build() => TransactionFilter.all;

  void select(TransactionFilter filter) => state = filter;
}

final transactionFilterProvider =
    NotifierProvider<TransactionFilterNotifier, TransactionFilter>(
  TransactionFilterNotifier.new,
);

class TransactionQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final transactionQueryProvider =
    NotifierProvider<TransactionQueryNotifier, String>(
  TransactionQueryNotifier.new,
);

/// Number of rows flagged "Needs Review" (drives the filter chip and the
/// bottom-navigation badge).
final needsReviewCountProvider = Provider<int>((ref) {
  return ref.watch(transactionsProvider).where((t) => t.needsReview).length;
});

/// Rows after applying the active filter chip and the search text.
final filteredTransactionsProvider = Provider<List<TransactionItem>>((ref) {
  final all = ref.watch(transactionsProvider);
  final filter = ref.watch(transactionFilterProvider);
  final query = ref.watch(transactionQueryProvider).trim().toLowerCase();
  final digits = query.replaceAll(RegExp(r'[^0-9]'), '');

  bool matchesFilter(TransactionItem t) => switch (filter) {
        TransactionFilter.all => true,
        TransactionFilter.needsReview => t.needsReview,
        TransactionFilter.sms => t.source == TransactionSource.sms,
        TransactionFilter.bankApp => t.source == TransactionSource.bankApp,
        TransactionFilter.manual => t.source == TransactionSource.manual,
      };

  bool matchesQuery(TransactionItem t) {
    if (query.isEmpty) return true;
    if (t.shopName.toLowerCase().contains(query) ||
        t.itemName.toLowerCase().contains(query) ||
        t.sourceLabel.toLowerCase().contains(query)) {
      return true;
    }
    return digits.isNotEmpty && t.amount.abs().toString().contains(digits);
  }

  return all.where((t) => matchesFilter(t) && matchesQuery(t)).toList();
});
