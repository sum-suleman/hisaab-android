import 'expense_category.dart';

/// Monthly spending target for an expense category in whole PKR.
class CategoryBudget {
  const CategoryBudget({
    required this.category,
    required this.monthlyLimit,
    this.isFixedBill = false,
    required this.updatedAt,
  });

  final ExpenseCategory category;

  /// Monthly budget cap in whole PKR.
  final int monthlyLimit;

  /// Whether this category represents a fixed recurring obligation.
  final bool isFixedBill;

  final DateTime updatedAt;

  CategoryBudget copyWith({
    ExpenseCategory? category,
    int? monthlyLimit,
    bool? isFixedBill,
    DateTime? updatedAt,
  }) {
    return CategoryBudget(
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      isFixedBill: isFixedBill ?? this.isFixedBill,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
