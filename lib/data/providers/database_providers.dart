import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/transaction_repository.dart';
import '../local/app_database.dart';
import '../repositories/drift_transaction_repository.dart';

/// Singleton Drift SQLite database instance disposed with the ProviderScope.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Primary Clean Architecture repository bound to Drift SQLite.
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftTransactionRepository(db);
});
