import 'expense_category.dart';
import 'transaction_source.dart';

/// Pure-Dart domain entity representing a financial transaction in PKR.
/// [amount] is signed: negative (< 0) for expenses, positive (> 0) for income.
class AppTransaction {
  const AppTransaction({
    required this.id,
    required this.shopName,
    required this.itemName,
    required this.amount,
    required this.source,
    required this.category,
    required this.dateTime,
    this.rawMerchant,
    this.sourceDetail,
    this.needsReview = false,
    this.confidenceScore = 1.0,
    this.rawMessageHash,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// Verified or resolved shop/merchant name (e.g., "Al-Fatah", "PSO Gulberg").
  final String shopName;

  /// Specific item or purpose (e.g., "Monthly Groceries", "Bike Fuel").
  final String itemName;

  /// Untouched raw merchant string from SMS/notification (e.g., "POS 88321 LHR").
  final String? rawMerchant;

  /// Signed amount in PKR (negative = expense, positive = income).
  final double amount;

  final TransactionSource source;

  /// Bank or wallet identifier (e.g., "SadaPay", "Meezan", "HBL", "8558").
  final String? sourceDetail;

  final ExpenseCategory category;
  final DateTime dateTime;

  /// True when merchant confidence is low and user confirmation is requested.
  final bool needsReview;

  /// Parser confidence score in [0.0, 1.0].
  final double confidenceScore;

  /// Normalized hash of raw alert text + timestamp bucket to prevent duplicates.
  final String? rawMessageHash;

  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isIncome => amount > 0;

  int get roundedAmount => amount.round();

  String get sourceLabel => switch (source) {
        TransactionSource.sms =>
          sourceDetail == null ? 'SMS' : 'SMS · $sourceDetail',
        TransactionSource.notification =>
          sourceDetail == null ? 'Bank App' : 'Bank App · $sourceDetail',
        TransactionSource.manual => 'Manual',
      };

  AppTransaction copyWith({
    String? id,
    String? shopName,
    String? itemName,
    String? rawMerchant,
    double? amount,
    TransactionSource? source,
    String? sourceDetail,
    ExpenseCategory? category,
    DateTime? dateTime,
    bool? needsReview,
    double? confidenceScore,
    String? rawMessageHash,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppTransaction(
      id: id ?? this.id,
      shopName: shopName ?? this.shopName,
      itemName: itemName ?? this.itemName,
      rawMerchant: rawMerchant ?? this.rawMerchant,
      amount: amount ?? this.amount,
      source: source ?? this.source,
      sourceDetail: sourceDetail ?? this.sourceDetail,
      category: category ?? this.category,
      dateTime: dateTime ?? this.dateTime,
      needsReview: needsReview ?? this.needsReview,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      rawMessageHash: rawMessageHash ?? this.rawMessageHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
