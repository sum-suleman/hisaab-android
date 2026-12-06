/// Origin channel from which a transaction was captured.
enum TransactionSource {
  sms,
  notification,
  manual;

  /// Alias matching the UI label terminology ("Bank App" notification).
  static const TransactionSource bankApp = notification;

  String get storageKey => name;

  String get displayLabel => switch (this) {
        TransactionSource.sms => 'SMS',
        TransactionSource.notification => 'Bank App',
        TransactionSource.manual => 'Manual',
      };

  static TransactionSource fromStorageKey(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'sms' => TransactionSource.sms,
      'notification' || 'bankapp' || 'bank_app' => TransactionSource.notification,
      'manual' => TransactionSource.manual,
      _ => TransactionSource.manual,
    };
  }
}
