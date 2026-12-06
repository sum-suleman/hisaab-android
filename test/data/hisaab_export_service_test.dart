import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisaab/data/local/app_database.dart';
import 'package:hisaab/data/repositories/drift_transaction_repository.dart';
import 'package:hisaab/data/services/hisaab_export_service.dart';
import 'package:hisaab/domain/models/app_transaction.dart';
import 'package:hisaab/domain/models/expense_category.dart';
import 'package:hisaab/domain/models/transaction_source.dart';
import 'package:hisaab/presentation/common/hisaab_widgets.dart';

void main() {
  late AppDatabase db;
  late DriftTransactionRepository repo;
  late Directory tempDir;
  late HisaabExportService service;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftTransactionRepository(db);
    await repo.seedInitialDataIfEmpty();

    tempDir = await Directory.systemTemp.createTemp('hisaab_export_test_');
    service = HisaabExportService(
      repository: repo,
      driveGateway: const LocalDriveBackupStagingGateway(),
      directoryProvider: () async => tempDir,
    );
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('exports RFC-4180 CSV with UTF-8 BOM and properly escaped fields', () async {
    final now = DateTime(2026, 12, 6, 15, 0);
    await repo.upsertTransaction(
      AppTransaction(
        id: 'tx-comma',
        shopName: 'Al-Fatah, Liberty',
        itemName: 'Tea, Sugar & "Snacks"',
        amount: -3200,
        source: TransactionSource.manual,
        category: ExpenseCategory.food,
        dateTime: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final result = await service.export(ExportFormat.csv, now: now);
    final file = File(result.filePath);
    expect(await file.exists(), isTrue);
    expect(result.fileName, 'hisaab_transactions_2026-12-06_150000.csv');

    final rawBytes = await file.readAsBytes();
    expect(rawBytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);

    final text = utf8.decode(rawBytes.sublist(3));
    expect(
      text,
      contains('Date,Time,Shop / Merchant,Item,Category,Source,Bank / Wallet,Type,Amount (PKR),Needs Review'),
    );
    expect(text, contains('"Al-Fatah, Liberty"'));
    expect(text, contains('"Tea, Sugar & ""Snacks"""'));
  });

  test('exports valid multi-sheet .xlsx workbook with PK ZIP signature', () async {
    final now = DateTime(2026, 12, 6, 15, 5);
    final result = await service.export(ExportFormat.excel, now: now);
    final file = File(result.filePath);

    expect(await file.exists(), isTrue);
    expect(result.fileName, 'hisaab_report_2026-12-06_150500.xlsx');

    final bytes = await file.readAsBytes();
    expect(bytes.sublist(0, 4), [0x50, 0x4B, 0x03, 0x04]);

    final rawArchiveText = latin1.decode(bytes);
    expect(rawArchiveText, contains('[Content_Types].xml'));
    expect(rawArchiveText, contains('xl/workbook.xml'));
    expect(rawArchiveText, contains('xl/worksheets/sheet1.xml'));
    expect(rawArchiveText, contains('xl/worksheets/sheet2.xml'));
    expect(rawArchiveText, contains('xl/worksheets/sheet3.xml'));
  });

  test('stages Google Drive backup file in backup directory', () async {
    final now = DateTime(2026, 12, 6, 15, 10);
    final result = await service.export(ExportFormat.googleDrive, now: now);

    expect(result.remoteDestination, isNotNull);
    expect(await File(result.filePath).exists(), isTrue);
    expect(await File(result.remoteDestination!).exists(), isTrue);
  });
}
