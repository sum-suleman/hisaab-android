import 'package:drift/drift.dart';

/// Primary local ledger storing manual, SMS, and banking notification entries.
@DataClassName('TransactionRow')
class Transactions extends Table {
  TextColumn get id => text()();

  TextColumn get shopName => text()();

  TextColumn get itemName =>
      text().withDefault(const Constant('Unlabeled Item'))();

  TextColumn get rawMerchant => text().nullable()();

  /// Signed PKR value (negative = expense, positive = income).
  RealColumn get amount => real()();

  /// 'sms' | 'notification' | 'manual'
  TextColumn get source => text()();

  /// Bank/wallet label such as 'SadaPay', 'Meezan', 'HBL', '8558'.
  TextColumn get sourceDetail => text().nullable()();

  /// ExpenseCategory storage key.
  TextColumn get category => text()();

  DateTimeColumn get occurredAt => dateTime()();

  BoolColumn get needsReview => boolean().withDefault(const Constant(false))();

  RealColumn get confidenceScore => real().withDefault(const Constant(1.0))();

  TextColumn get rawMessageHash => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Permanent shop aliases learned from user review confirmations.
@DataClassName('MerchantAliasRow')
class MerchantAliases extends Table {
  /// Normalized uppercase raw bank string (e.g., 'POS 88321 LHR').
  TextColumn get rawMerchant => text()();

  TextColumn get aliasName => text()();

  TextColumn get defaultItemName => text().nullable()();

  TextColumn get category => text()();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {rawMerchant};
}

/// Per-category monthly budget caps in whole PKR.
@DataClassName('CategoryBudgetRow')
class CategoryBudgets extends Table {
  TextColumn get category => text()();

  IntColumn get monthlyLimit => integer()();

  BoolColumn get isFixedBill => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {category};
}

/// Single-row (id = 1) local settings and privacy allowlist configuration.
@DataClassName('AppPreferenceRow')
class AppPreferences extends Table {
  IntColumn get id => integer()();

  IntColumn get monthlyBudget => integer().withDefault(const Constant(80000))();

  IntColumn get fixedBills => integer().withDefault(const Constant(12000))();

  BoolColumn get biometricLockEnabled =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get smsCaptureEnabled =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get notificationCaptureEnabled =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();

  TextColumn get allowlistedSendersJson => text()();

  TextColumn get allowlistedPackagesJson => text()();

  TextColumn get displayName => text().withDefault(const Constant(''))();

  TextColumn get email => text().withDefault(const Constant(''))();

  TextColumn get photoUrl => text().nullable()();

  /// 'none' | 'google' | 'email' | 'guest'
  TextColumn get authProvider => text().withDefault(const Constant('none'))();

  BoolColumn get isAuthenticated =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get storeRawText => boolean().withDefault(const Constant(false))();

  TextColumn get passwordHash => text().nullable()();

  TextColumn get pendingOtp => text().nullable()();

  BoolColumn get emailVerified =>
      boolean().withDefault(const Constant(false))();

  TextColumn get budgetAlertPrefsJson =>
      text().withDefault(const Constant('{}'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
