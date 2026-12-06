import 'expense_category.dart';

/// Permanent mapping rule from a raw bank merchant string to a clean shop name.
class MerchantAlias {
  const MerchantAlias({
    required this.rawMerchant,
    required this.aliasName,
    required this.category,
    this.defaultItemName,
    required this.updatedAt,
  });

  /// Normalized uppercase raw bank string (e.g., "POS 88321 LHR").
  final String rawMerchant;

  /// User-assigned permanent shop name (e.g., "Jalal Sons").
  final String aliasName;

  final ExpenseCategory category;

  /// Optional default item description applied on future auto-captures.
  final String? defaultItemName;

  final DateTime updatedAt;

  static String normalizeKey(String raw) => raw.trim().toUpperCase();

  MerchantAlias copyWith({
    String? rawMerchant,
    String? aliasName,
    ExpenseCategory? category,
    String? defaultItemName,
    DateTime? updatedAt,
  }) {
    return MerchantAlias(
      rawMerchant: rawMerchant ?? this.rawMerchant,
      aliasName: aliasName ?? this.aliasName,
      category: category ?? this.category,
      defaultItemName: defaultItemName ?? this.defaultItemName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
