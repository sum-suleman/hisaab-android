import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/financial_capture_bridge.dart';
import '../common/hisaab_widgets.dart';
import '../settings/settings_screen.dart';
import 'transactions_view_model.dart';
import 'widgets/add_transaction_sheet.dart';
import 'widgets/review_transaction_sheet.dart';

enum _LedgerFilter {
  all,
  expenses,
  income,
  autoCaptured,
  needsReview,
  sms,
  bankApp,
  manual,
}

extension on _LedgerFilter {
  String get label => switch (this) {
    _LedgerFilter.all => 'All',
    _LedgerFilter.expenses => 'Expenses',
    _LedgerFilter.income => 'Income',
    _LedgerFilter.autoCaptured => 'Auto-Captured',
    _LedgerFilter.needsReview => 'Needs Review',
    _LedgerFilter.sms => 'SMS',
    _LedgerFilter.bankApp => 'Bank App',
    _LedgerFilter.manual => 'Manual',
  };
}

/// Transactions tab: search, filter chips, grouped list, Add expense FAB.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final TextEditingController _search = TextEditingController();
  _LedgerFilter _ledgerFilter = _LedgerFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openAdd() {
    showAddTransactionSheet(
      context,
      onSave: (input) {
        final now = DateTime.now();
        // HOOK: Connect to Riverpod provider (transactionsProvider.notifier.add -> SQLite)
        ref
            .read(transactionsProvider.notifier)
            .add(
              TransactionItem(
                id: 'tx-${now.microsecondsSinceEpoch}',
                shopName: input.shopName,
                itemName: input.itemName,
                source: TransactionSource.manual,
                amount: -input.amount,
                dateTime: DateTime(
                  input.date.year,
                  input.date.month,
                  input.date.day,
                  now.hour,
                  now.minute,
                ),
                category: input.category,
              ),
            );
        _toast('Expense saved');
      },
    );
  }

  Future<void> _scanInbox() async {
    final scan = await ref
        .read(financialCaptureBridgeProvider)
        .scanRecentSmsInbox();
    ref.invalidate(capturePermissionStatusProvider);
    if (!mounted) return;
    _toast(
      'Scanned ${scan.scanned} SMS • Imported ${scan.imported} new transfers',
    );
  }

  Future<void> _deleteWithUndo(TransactionItem item) async {
    await ref.read(transactionsProvider.notifier).delete(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.shopName} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => ref.read(transactionsProvider.notifier).add(item),
          ),
        ),
      );
  }

  void _selectFilter(_LedgerFilter option) {
    setState(() => _ledgerFilter = option);
    final providerFilter = switch (option) {
      _LedgerFilter.all ||
      _LedgerFilter.expenses ||
      _LedgerFilter.income ||
      _LedgerFilter.autoCaptured => TransactionFilter.all,
      _LedgerFilter.needsReview => TransactionFilter.needsReview,
      _LedgerFilter.sms => TransactionFilter.sms,
      _LedgerFilter.bankApp => TransactionFilter.bankApp,
      _LedgerFilter.manual => TransactionFilter.manual,
    };
    ref.read(transactionFilterProvider.notifier).select(providerFilter);
  }

  void _openReview(TransactionItem item) {
    showReviewTransactionSheet(
      context,
      transaction: item,
      onDelete: () {
        unawaited(ref.read(transactionsProvider.notifier).delete(item.id));
        _toast('Transaction deleted');
      },
      onSubmit: (result) {
        // HOOK: Connect to Riverpod provider (update row + persist alias rule)
        ref
            .read(transactionsProvider.notifier)
            .applyReview(
              id: item.id,
              shopName: result.shopName,
              itemName: result.itemName,
              category: result.category,
              permanentlyName: result.permanentlyName,
            );
        final raw = item.rawBankString;
        if (result.permanentlyName && raw != null) {
          ref
              .read(shopAliasesProvider.notifier)
              .save(
                ShopAlias(
                  rawString: raw,
                  shopName: result.shopName,
                  category: result.category,
                ),
              );
          _toast('Future alerts from $raw will be saved as ${result.shopName}');
        } else {
          _toast('Transaction updated');
        }
      },
    );
  }

  List<_ListEntry> _buildEntries(List<TransactionItem> items) {
    final groups = <DateTime, List<TransactionItem>>{};
    for (final item in items) {
      final day = DateTime(
        item.dateTime.year,
        item.dateTime.month,
        item.dateTime.day,
      );
      groups.putIfAbsent(day, () => <TransactionItem>[]).add(item);
    }
    final entries = <_ListEntry>[];
    groups.forEach((day, list) {
      final net = list.fold<int>(0, (sum, t) => sum + t.amount);
      entries.add(_ListEntry.header(day, net));
      for (final item in list) {
        entries.add(_ListEntry.item(item));
      }
    });
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final all = ref.watch(transactionsProvider);
    final filtered = ref.watch(filteredTransactionsProvider);
    final filter = ref.watch(transactionFilterProvider);
    final reviewCount = ref.watch(needsReviewCountProvider);
    final visibleTransactions = switch (_ledgerFilter) {
      _LedgerFilter.expenses =>
        filtered.where((item) => item.amount < 0).toList(),
      _LedgerFilter.income =>
        filtered.where((item) => item.amount > 0).toList(),
      _LedgerFilter.autoCaptured =>
        filtered
            .where((item) => item.source != TransactionSource.manual)
            .toList(),
      _ => filtered,
    };
    final entries = _buildEntries(visibleTransactions);
    final month = DateFormat('MMM y')
        .format(all.isEmpty ? DateTime.now() : all.first.dateTime);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(child: Text('Your ledger', style: s.headline)),
                IconButton(
                  tooltip: 'Sync SMS & Notifications',
                  onPressed: _scanInbox,
                  icon: Icon(Icons.sync_rounded, color: c.primary),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: c.chip,
                    borderRadius: BorderRadius.circular(HisaabRadius.chip),
                  ),
                  child: Text(
                    month,
                    style: s.labelM.copyWith(color: c.textMuted),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _search,
              style: s.bodyL,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                ref.read(transactionQueryProvider.notifier).setQuery(value);
                setState(() {});
              },
              decoration: HisaabInput.decoration(
                context,
                hint: 'Search merchant, note or amount',
                prefixIcon: Icon(Icons.search_rounded, color: c.textMuted),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(Icons.close_rounded, color: c.textMuted),
                        onPressed: () {
                          _search.clear();
                          ref
                              .read(transactionQueryProvider.notifier)
                              .setQuery('');
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _LedgerFilter.values.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final option = _LedgerFilter.values[index];
                final selected = switch (option) {
                  _LedgerFilter.all =>
                    _ledgerFilter == option && filter == TransactionFilter.all,
                  _LedgerFilter.expenses ||
                  _LedgerFilter.income ||
                  _LedgerFilter.autoCaptured => _ledgerFilter == option,
                  _LedgerFilter.needsReview =>
                    _ledgerFilter == option &&
                        filter == TransactionFilter.needsReview,
                  _LedgerFilter.sms =>
                    _ledgerFilter == option && filter == TransactionFilter.sms,
                  _LedgerFilter.bankApp =>
                    _ledgerFilter == option &&
                        filter == TransactionFilter.bankApp,
                  _LedgerFilter.manual =>
                    _ledgerFilter == option &&
                        filter == TransactionFilter.manual,
                };
                return _FilterChip(
                  label: option == _LedgerFilter.needsReview
                      ? 'Review $reviewCount'
                      : option.label,
                  selected: selected,
                  onTap: () => _selectFilter(option),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: entries.isEmpty
                ? _EmptyState(
                    onScan: _scanInbox,
                    onAdd: _openAdd,
                    filtered: all.isNotEmpty,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final item = entry.item;
                      if (item != null) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Dismissible(
                            key: ValueKey<String>(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 22),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: c.expenseBg,
                                borderRadius: BorderRadius.circular(
                                  HisaabRadius.item,
                                ),
                              ),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                color: c.expense,
                              ),
                            ),
                            onDismissed: (_) =>
                                unawaited(_deleteWithUndo(item)),
                            child: TransactionListItem(
                              item: item,
                              onTap: () => _openReview(item),
                            ),
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                transactionDayLabel(entry.day!),
                                style: s.labelM.copyWith(color: c.textMuted),
                              ),
                            ),
                            Text(
                              Pkr.signed(entry.net!),
                              style: Pkr.amountStyle(
                                context,
                                base: s.caption,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Either a day header (with that day's net total) or a transaction row.
class _ListEntry {
  const _ListEntry._({this.day, this.net, this.item});

  factory _ListEntry.header(DateTime day, int net) =>
      _ListEntry._(day: day, net: net);

  factory _ListEntry.item(TransactionItem item) => _ListEntry._(item: item);

  final DateTime? day;
  final int? net;
  final TransactionItem? item;
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? c.primary : c.card,
            borderRadius: BorderRadius.circular(HisaabRadius.chip),
            border: Border.all(color: selected ? c.primary : c.border),
          ),
          child: Text(
            label,
            style: s.labelM.copyWith(
              fontSize: 12,
              color: selected ? c.onPrimary : c.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.onScan,
    required this.onAdd,
    required this.filtered,
  });

  final VoidCallback onScan;
  final VoidCallback onAdd;
  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: c.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_off_rounded, color: c.primary, size: 30),
            ),
            const SizedBox(height: 16),
            Text(
              filtered ? 'No matches yet' : 'Your story starts here',
              style: s.titleM,
            ),
            const SizedBox(height: 6),
            Text(
              filtered
                  ? 'Adjust the search or choose another filter to see more activity.'
                  : 'Bring your everyday spending into one clear, calm view.',
              textAlign: TextAlign.center,
              style: s.bodyM.copyWith(color: c.textMuted),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onScan,
                icon: const Icon(Icons.sync_rounded),
                label: const Text('Scan SMS inbox'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add transaction'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One transaction row: avatar, shop name, custom item name, source pill,
/// confidence badge ("Needs Review") and PKR amount.
class TransactionListItem extends StatelessWidget {
  const TransactionListItem({super.key, required this.item, this.onTap});

  final TransactionItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final bank = _BankBadge.forItem(item);
    final ink = item.needsReview ? c.review : bank.color;
    final avatarBackground = item.needsReview
        ? c.reviewBg
        : ink.withValues(alpha: 0.16);
    final amountColor = item.isIncome ? c.income : c.expense;

    return HisaabCard(
      radius: HisaabRadius.item,
      padding: const EdgeInsets.all(14),
      borderColor: item.needsReview ? c.review : null,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: avatarBackground,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  bank.monogram,
                  style: s.labelM.copyWith(color: ink),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: c.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.border),
                  ),
                  child: Icon(
                    item.category.icon,
                    size: 11,
                    color: item.category.ink(c),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.shopName,
                  style: s.labelL,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  'Item: ${item.itemName}',
                  style: s.caption.copyWith(color: c.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.chip,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.sourceLabel,
                        style: s.overline.copyWith(color: c.textMuted),
                      ),
                    ),
                    if (item.needsReview)
                      HisaabPill(
                        label: 'Needs Review',
                        background: c.reviewBg,
                        foreground: c.review,
                        icon: Icons.warning_amber_rounded,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Pkr.signed(item.amount),
                style: Pkr.amountStyle(
                  context,
                  base: s.labelL,
                  color: amountColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('h:mm a').format(item.dateTime),
                style: s.caption.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BankBadge {
  const _BankBadge(this.monogram, this.color);

  final String monogram;
  final Color color;

  factory _BankBadge.forItem(TransactionItem item) {
    final source = (item.sourceDetail ?? item.shopName).toLowerCase();
    if (source.contains('meezan')) {
      return const _BankBadge('M', Color(0xFF168552));
    }
    if (source.contains('hbl')) {
      return const _BankBadge('HBL', Color(0xFF159447));
    }
    if (source.contains('sadapay')) {
      return const _BankBadge('S', Color(0xFF5233A5));
    }
    if (source.contains('nayapay')) {
      return const _BankBadge('N', Color(0xFF2879B9));
    }
    if (source.contains('meezan')) {
      return const _BankBadge('MB', Color(0xFF168552));
    }
    if (source.contains('jazzcash')) {
      return const _BankBadge('J', Color(0xFF9C1834));
    }
    if (source.contains('easypaisa')) {
      return const _BankBadge('E', Color(0xFF49A942));
    }
    if (source.contains('raast')) {
      return const _BankBadge('R', Color(0xFF197B70));
    }
    if (item.source == TransactionSource.manual) {
      return const _BankBadge('Rs', Color(0xFF53645D));
    }
    if (item.shopName.isEmpty) return const _BankBadge('?', Color(0xFF53645D));
    return _BankBadge(
      item.shopName.substring(0, 1).toUpperCase(),
      item.category.ink(HisaabColors.light),
    );
  }
}
