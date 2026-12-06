/// Core Hisaab spending and income categories.
enum ExpenseCategory {
  food,
  transport,
  bills,
  shopping,
  health,
  education,
  income;

  static const List<ExpenseCategory> expenseCategories = <ExpenseCategory>[
    ExpenseCategory.food,
    ExpenseCategory.transport,
    ExpenseCategory.bills,
    ExpenseCategory.shopping,
    ExpenseCategory.health,
    ExpenseCategory.education,
  ];

  bool get isExpense => this != ExpenseCategory.income;

  String get storageKey => name;

  String get label => switch (this) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.transport => 'Transport',
        ExpenseCategory.bills => 'Bills',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.health => 'Health',
        ExpenseCategory.education => 'Education',
        ExpenseCategory.income => 'Income',
      };

  String get budgetName => switch (this) {
        ExpenseCategory.food => 'Food & Dining',
        ExpenseCategory.transport => 'Transport',
        ExpenseCategory.bills => 'Bills & Utilities',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.health => 'Health',
        ExpenseCategory.education => 'Education',
        ExpenseCategory.income => 'Income',
      };

  static ExpenseCategory fromStorageKey(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'food' => ExpenseCategory.food,
      'transport' => ExpenseCategory.transport,
      'bills' => ExpenseCategory.bills,
      'shopping' => ExpenseCategory.shopping,
      'health' => ExpenseCategory.health,
      'education' => ExpenseCategory.education,
      'income' => ExpenseCategory.income,
      _ => ExpenseCategory.shopping,
    };
  }
}
