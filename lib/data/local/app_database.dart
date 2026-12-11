import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/hisaab_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Transactions,
    MerchantAliases,
    CategoryBudgets,
    AppPreferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Constructor for isolated unit and repository tests (e.g. NativeDatabase.memory()).
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(appPreferences, appPreferences.displayName);
            await m.addColumn(appPreferences, appPreferences.email);
            await m.addColumn(appPreferences, appPreferences.photoUrl);
            await m.addColumn(appPreferences, appPreferences.authProvider);
            await m.addColumn(appPreferences, appPreferences.isAuthenticated);
            await m.addColumn(appPreferences, appPreferences.storeRawText);
            await m.addColumn(appPreferences, appPreferences.passwordHash);
            await m.addColumn(appPreferences, appPreferences.pendingOtp);
            await m.addColumn(appPreferences, appPreferences.emailVerified);
            await m.addColumn(
              appPreferences,
              appPreferences.budgetAlertPrefsJson,
            );
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(docsDir.path, 'hisaab.sqlite'));
    return NativeDatabase.createInBackground(dbFile);
  });
}
