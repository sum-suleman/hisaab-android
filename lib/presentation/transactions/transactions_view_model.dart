import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';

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

/// Realistic Pakistani sample data (Rs.) for the design review build.
List<TransactionItem> _sampleTransactions() {
  final now = DateTime.now();
  DateTime at(int daysAgo, int hour, int minute) =>
      DateTime(now.year, now.month, now.day - daysAgo, hour, minute);

  return <TransactionItem>[
    TransactionItem(
      id: 'tx-1001',
      shopName: 'Al-Fatah',
      itemName: 'Monthly Groceries',
      source: TransactionSource.bankApp,
      sourceDetail: 'SadaPay',
      amount: -6450,
      dateTime: at(0, 14, 14),
      category: TxCategory.food,
    ),
    TransactionItem(
      id: 'tx-1002',
      shopName: 'POS 88321 LHR',
      itemName: 'Unlabeled Item',
      source: TransactionSource.sms,
      sourceDetail: 'Meezan',
      amount: -2300,
      dateTime: at(0, 13, 42),
      category: TxCategory.shopping,
      needsReview: true,
      rawBankString: 'POS 88321 LHR',
    ),
    TransactionItem(
      id: 'tx-1003',
      shopName: 'PSO Gulberg',
      itemName: 'Bike Fuel',
      source: TransactionSource.sms,
      sourceDetail: 'HBL',
      amount: -1500,
      dateTime: at(0, 9, 5),
      category: TxCategory.transport,
      rawBankString: 'PSO GULBERG LHR',
    ),
    TransactionItem(
      id: 'tx-1004',
      shopName: 'Salary · Techlogix',
      itemName: 'Monthly Salary',
      source: TransactionSource.sms,
      sourceDetail: '8558',
      amount: 85000,
      dateTime: at(1, 16, 30),
      category: TxCategory.income,
      rawBankString: 'IBFT CR TECHLOGIX',
    ),
    TransactionItem(
      id: 'tx-1005',
      shopName: 'K-Electric',
      itemName: 'Electricity Bill',
      source: TransactionSource.bankApp,
      sourceDetail: 'JazzCash',
      amount: -8200,
      dateTime: at(1, 11, 10),
      category: TxCategory.bills,
    ),
    TransactionItem(
      id: 'tx-1006',
      shopName: 'Foodpanda',
      itemName: 'Dinner Order',
      source: TransactionSource.bankApp,
      sourceDetail: 'NayaPay',
      amount: -1150,
      dateTime: at(1, 21, 5),
      category: TxCategory.food,
    ),
    TransactionItem(
      id: 'tx-1007',
      shopName: 'Khaadi MM Alam',
      itemName: 'Eid shopping',
      source: TransactionSource.manual,
      amount: -1250,
      dateTime: at(3, 18, 20),
      category: TxCategory.shopping,
    ),
    TransactionItem(
      id: 'tx-1008',
      shopName: 'Urdu Bazar Books',
      itemName: 'Course Books',
      source: TransactionSource.manual,
      amount: -2800,
      dateTime: at(4, 12, 0),
      category: TxCategory.education,
    ),
  ];
}

class TransactionsNotifier extends Notifier<List<TransactionItem>> {
  @override
  List<TransactionItem> build() {
    // HOOK: Connect to Riverpod provider
    // Replace with a stream from the SQLite transactions repository.
    final items = _sampleTransactions();
    items.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return items;
  }

  void add(TransactionItem item) {
    // HOOK: Connect to Riverpod provider (insert into SQLite)
    final next = <TransactionItem>[item, ...state];
    next.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    state = next;
  }

  /// Applies a review. With [permanentlyName] every other low-confidence row
  /// that came from the same bank string is renamed as well.
  void applyReview({
    required String id,
    required String shopName,
    required String itemName,
    required TxCategory category,
    required bool permanentlyName,
  }) {
    // HOOK: Connect to Riverpod provider (update rows + save alias in SQLite)
    final index = state.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final raw = state[index].rawBankString;
    state = <TransactionItem>[
      for (final t in state)
        if (t.id == id)
          t.copyWith(
            shopName: shopName,
            itemName: itemName,
            category: category,
            needsReview: false,
          )
        else if (permanentlyName &&
            raw != null &&
            t.needsReview &&
            t.rawBankString == raw)
          t.copyWith(shopName: shopName, category: category, needsReview: false)
        else
          t,
    ];
  }
}

final transactionsProvider =
    NotifierProvider<TransactionsNotifier, List<TransactionItem>>(
  TransactionsNotifier.new,
);

class ShopAliasesNotifier extends Notifier<Map<String, ShopAlias>> {
  @override
  Map<String, ShopAlias> build() => const <String, ShopAlias>{};

  void save(ShopAlias alias) {
    // HOOK: Connect to Riverpod provider
    // Persist to SQLite so the SMS / notification parser can apply it to
    // future alerts from the same bank string automatically.
    state = <String, ShopAlias>{...state, alias.rawString: alias};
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