import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/app_transaction.dart';
import '../../domain/models/category_budget.dart';
import '../../domain/models/expense_category.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../presentation/common/hisaab_widgets.dart';
import '../providers/database_providers.dart';
import 'google_auth_gateway.dart';
import 'xlsx_workbook_builder.dart';

class ExportResult {
  const ExportResult({
    required this.format,
    required this.filePath,
    required this.fileName,
    required this.transactionCount,
    required this.summaryMessage,
    this.remoteDestination,
  });

  final ExportFormat format;
  final String filePath;
  final String fileName;
  final int transactionCount;
  final String summaryMessage;
  final String? remoteDestination;
}

abstract class GoogleDriveBackupGateway {
  Future<String> backupFile(File file, {required String mimeType});
}

class LocalDriveBackupStagingGateway implements GoogleDriveBackupGateway {
  const LocalDriveBackupStagingGateway();

  @override
  Future<String> backupFile(File file, {required String mimeType}) async {
    final backupDir = Directory(p.join(file.parent.path, 'google_drive_backup'));
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    final destination = p.join(backupDir.path, p.basename(file.path));
    await file.copy(destination);
    return destination;
  }
}

class GoogleAuthHttpClient extends http.BaseClient {
  GoogleAuthHttpClient(this._headers, [http.Client? inner])
      : _inner = inner ?? http.Client();

  final Map<String, String> _headers;
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }
}

class LiveGoogleDriveBackupGateway implements GoogleDriveBackupGateway {
  LiveGoogleDriveBackupGateway({
    required this.authGateway,
    this.localFallback = const LocalDriveBackupStagingGateway(),
    this.clientFactory,
  });

  final HisaabGoogleAuthGateway authGateway;
  final GoogleDriveBackupGateway localFallback;
  final http.Client Function(Map<String, String> headers)? clientFactory;

  @override
  Future<String> backupFile(File file, {required String mimeType}) async {
    try {
      final headers = await authGateway.authorizationHeaders(
        promptIfNecessary: true,
      );
      if (headers == null) {
        final localPath = await localFallback.backupFile(
          file,
          mimeType: mimeType,
        );
        return 'local:$localPath';
      }
      final client = clientFactory?.call(headers) ?? GoogleAuthHttpClient(headers);
      final api = drive.DriveApi(client);
      final folderId = await _ensureBackupFolder(api);
      final media = drive.Media(file.openRead(), await file.length());
      final created = await api.files.create(
        drive.File()
          ..name = p.basename(file.path)
          ..parents = [folderId],
        uploadMedia: media,
      );
      return created.id ?? 'drive:${p.basename(file.path)}';
    } catch (_) {
      final localPath = await localFallback.backupFile(
        file,
        mimeType: mimeType,
      );
      return 'local-fallback:$localPath';
    }
  }

  Future<String> _ensureBackupFolder(drive.DriveApi api) async {
    try {
      final existing = await api.files.list(
        q: "name = 'Hisaab Backups' and mimeType = 'application/vnd.google-apps.folder' and trashed = false",
        spaces: 'drive',
        $fields: 'files(id,name)',
      );
      final id = existing.files?.firstOrNull?.id;
      if (id != null && id.isNotEmpty) return id;

      final folder = await api.files.create(
        drive.File()
          ..name = 'Hisaab Backups'
          ..mimeType = 'application/vnd.google-apps.folder',
      );
      if (folder.id != null && folder.id!.isNotEmpty) return folder.id!;
    } catch (_) {
      // Fall through to hidden appDataFolder when Drive folder APIs fail.
    }
    return 'appDataFolder';
  }
}

final googleDriveGatewayProvider = Provider<GoogleDriveBackupGateway>((ref) {
  return LiveGoogleDriveBackupGateway(
    authGateway: ref.watch(googleAuthGatewayProvider),
  );
});

final exportServiceProvider = Provider<HisaabExportService>((ref) {
  return HisaabExportService(
    repository: ref.watch(transactionRepositoryProvider),
    driveGateway: ref.watch(googleDriveGatewayProvider),
  );
});

class HisaabExportService {
  HisaabExportService({
    required this.repository,
    required this.driveGateway,
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory;

  final TransactionRepository repository;
  final GoogleDriveBackupGateway driveGateway;
  final Future<Directory> Function() _directoryProvider;

  Future<ExportResult> export(ExportFormat format, {DateTime? now}) async {
    final timestamp = now ?? DateTime.now();
    final transactions = await repository.getAllTransactions();
    final budgets = await repository.watchCategoryBudgets().first;
    final settings = await repository.watchSettings().first;

    final baseDir = await _directoryProvider();
    final exportDir = Directory(p.join(baseDir.path, 'exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final stamp = DateFormat('yyyy-MM-dd_HHmmss').format(timestamp);

    switch (format) {
      case ExportFormat.csv:
        final fileName = 'hisaab_transactions_$stamp.csv';
        final file = File(p.join(exportDir.path, fileName));
        await file.writeAsBytes([0xEF, 0xBB, 0xBF, ...utf8.encode(buildCsv(transactions))]);
        return ExportResult(
          format: format,
          filePath: file.path,
          fileName: fileName,
          transactionCount: transactions.length,
          summaryMessage: 'CSV exported (${transactions.length} rows) to $fileName',
        );

      case ExportFormat.excel:
        final fileName = 'hisaab_report_$stamp.xlsx';
        final file = File(p.join(exportDir.path, fileName));
        final bytes = buildXlsxBytes(
          transactions: transactions,
          budgets: budgets,
          settings: settings,
          exportedAt: timestamp,
        );
        await file.writeAsBytes(bytes, flush: true);
        return ExportResult(
          format: format,
          filePath: file.path,
          fileName: fileName,
          transactionCount: transactions.length,
          summaryMessage: 'Excel workbook saved (${transactions.length} rows) as $fileName',
        );

      case ExportFormat.googleDrive:
        final fileName = 'hisaab_backup_$stamp.xlsx';
        final file = File(p.join(exportDir.path, fileName));
        final bytes = buildXlsxBytes(
          transactions: transactions,
          budgets: budgets,
          settings: settings,
          exportedAt: timestamp,
        );
        await file.writeAsBytes(bytes, flush: true);
        final remotePath = await driveGateway.backupFile(
          file,
          mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        );
        final uploadedToDrive = !remotePath.startsWith('local');
        return ExportResult(
          format: format,
          filePath: file.path,
          fileName: fileName,
          transactionCount: transactions.length,
          remoteDestination: remotePath,
          summaryMessage: uploadedToDrive
              ? 'Uploaded $fileName to Google Drive (Hisaab Backups)'
              : 'Saved $fileName locally. Sign in with Google to upload to Drive.',
        );
    }
  }

  String buildCsv(List<AppTransaction> transactions) {
    final buffer = StringBuffer()
      ..writeln(
        'Date,Time,Shop / Merchant,Item,Category,Source,Bank / Wallet,Type,Amount (PKR),Needs Review',
      );
    final dateFmt = DateFormat('yyyy-MM-dd');
    final timeFmt = DateFormat('HH:mm');

    for (final tx in transactions) {
      final row = [
        dateFmt.format(tx.dateTime),
        timeFmt.format(tx.dateTime),
        tx.shopName,
        tx.itemName,
        _categoryLabel(tx.category),
        tx.source.storageKey,
        tx.sourceDetail ?? '',
        tx.isIncome ? 'Income' : 'Expense',
        tx.roundedAmount.toString(),
        tx.needsReview ? 'Yes' : 'No',
      ].map(_escapeCsvCell).join(',');
      buffer.writeln(row);
    }
    return buffer.toString();
  }

  String _categoryLabel(ExpenseCategory category) => switch (category) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.transport => 'Transport',
        ExpenseCategory.bills => 'Bills',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.health => 'Health',
        ExpenseCategory.education => 'Education',
        ExpenseCategory.income => 'Income',
      };

  String _escapeCsvCell(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  Uint8List buildXlsxBytes({
    required List<AppTransaction> transactions,
    required List<CategoryBudget> budgets,
    required AppSettings settings,
    required DateTime exportedAt,
  }) {
    final dateFmt = DateFormat('yyyy-MM-dd');
    final timeFmt = DateFormat('HH:mm');

    final txRows = <List<XlsxCell>>[
      const [
        XlsxCell.text('Date', bold: true),
        XlsxCell.text('Time', bold: true),
        XlsxCell.text('Shop / Merchant', bold: true),
        XlsxCell.text('Item', bold: true),
        XlsxCell.text('Category', bold: true),
        XlsxCell.text('Source', bold: true),
        XlsxCell.text('Bank / Wallet', bold: true),
        XlsxCell.text('Type', bold: true),
        XlsxCell.text('Amount (PKR)', bold: true),
        XlsxCell.text('Needs Review', bold: true),
      ],
      for (final tx in transactions)
        [
          XlsxCell.text(dateFmt.format(tx.dateTime)),
          XlsxCell.text(timeFmt.format(tx.dateTime)),
          XlsxCell.text(tx.shopName),
          XlsxCell.text(tx.itemName),
          XlsxCell.text(_categoryLabel(tx.category)),
          XlsxCell.text(tx.source.storageKey),
          XlsxCell.text(tx.sourceDetail ?? ''),
          XlsxCell.text(tx.isIncome ? 'Income' : 'Expense'),
          XlsxCell.number(tx.roundedAmount),
          XlsxCell.text(tx.needsReview ? 'Yes' : 'No'),
        ],
    ];

    final limitByCategory = <ExpenseCategory, int>{
      for (final b in budgets) b.category: b.monthlyLimit,
    };

    final catRows = <List<XlsxCell>>[
      const [
        XlsxCell.text('Category', bold: true),
        XlsxCell.text('Transaction Count', bold: true),
        XlsxCell.text('Total Spent (PKR)', bold: true),
        XlsxCell.text('Monthly Limit (PKR)', bold: true),
        XlsxCell.text('Remaining (PKR)', bold: true),
      ],
    ];

    for (final cat in ExpenseCategory.values) {
      if (cat == ExpenseCategory.income) continue;
      final matching = transactions.where((t) => !t.isIncome && t.category == cat).toList();
      final spent = matching.fold<int>(0, (sum, t) => sum + t.roundedAmount.abs());
      final limit = limitByCategory[cat] ?? 0;
      catRows.add([
        XlsxCell.text(_categoryLabel(cat)),
        XlsxCell.number(matching.length),
        XlsxCell.number(spent),
        XlsxCell.number(limit),
        XlsxCell.number(limit - spent),
      ]);
    }

    final totalSpent = transactions.where((t) => !t.isIncome).fold<int>(0, (s, t) => s + t.roundedAmount.abs());
    final totalIncome = transactions.where((t) => t.isIncome).fold<int>(0, (s, t) => s + t.roundedAmount);

    final overviewRows = <List<XlsxCell>>[
      const [XlsxCell.text('Metric', bold: true), XlsxCell.text('Value', bold: true)],
      [const XlsxCell.text('Exported At'), XlsxCell.text(DateFormat('yyyy-MM-dd HH:mm').format(exportedAt))],
      [const XlsxCell.text('Monthly Budget (PKR)'), XlsxCell.number(settings.monthlyBudget)],
      [const XlsxCell.text('Fixed Bills Target (PKR)'), XlsxCell.number(settings.fixedBills)],
      [const XlsxCell.text('Total Recorded Expenses (PKR)'), XlsxCell.number(totalSpent)],
      [const XlsxCell.text('Total Recorded Income (PKR)'), XlsxCell.number(totalIncome)],
      [const XlsxCell.text('Net Cashflow (PKR)'), XlsxCell.number(totalIncome - totalSpent)],
    ];

    return XlsxWorkbookBuilder.build(
      transactionsRows: txRows,
      categoryRows: catRows,
      overviewRows: overviewRows,
    );
  }
}
