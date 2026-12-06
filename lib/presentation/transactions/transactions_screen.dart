import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../common/hisaab_widgets.dart';
import 'transactions_view_model.dart';
import 'widgets/add_transaction_sheet.dart';
import 'widgets/review_transaction_sheet.dart';

/// Transactions tab: search, filter chips, grouped list, Add expense FAB.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final TextEditingController _search = TextEditingController();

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
        ref.read(transactionsProvider.notifier).add(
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

  void _openReview(TransactionItem item) {
    showReviewTransactionSheet(
      context,
      transaction: item,
      onSubmit: (result) {
        // HOOK: Connect to Riverpod provider (update row + persist alias rule)
        ref.read(transactionsProvider.notifier).applyReview(
              id: item.id,
              shopName: result.shopName,
              itemName: result.itemName,
              category: result.category,
              permanentlyName: result.permanentlyName,
            );
        final raw = item.rawBankString;
        if (result.permanentlyName && raw != null) {
          ref.read(shopAliasesProvider.notifier).save(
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
    final entries = _buildEntries(filtered);
    final month = DateFormat('MMM y').format(
      all.isEmpty ? DateTime.now() : all.first.dateTime,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: HisaabShadows.glow(c.primary),
        ),
        child: FloatingActionButton.extended(
          heroTag: 'transactions_fab',
          onPressed: _openAdd,
          elevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          highlightElevation: 0,
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          shape: const StadiumBorder(),
          icon: const Icon(Icons.add_rounded),
          label: Text(
            'Add expense',
            style: s.labelL.copyWith(color: c.onPrimary),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(child: Text('Transactions', style: s.headline)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
              decoration: InputDecoration(
                hintText: 'Search shop, item or amount',
                hintStyle: s.bodyL.copyWith(color: c.textMuted),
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
                filled: true,
                fillColor: c.chip,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: c.primary, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  for (final option in TransactionFilter.values) ...[
                    _FilterChip(
                      label: option == TransactionFilter.needsReview
                          ? 'Needs Review ($reviewCount)'
                          : option.label,
                      selected: option == filter,
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .select(option),
                    ),
                    if (option != TransactionFilter.values.last)
                      const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: entries.isEmpty
                ? const _EmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final item = entry.item;
                      if (item != null) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TransactionListItem(
                            item: item,
                            onTap: () => _openReview(item),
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
                              style: s.caption.copyWith(color: c.textMuted),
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.primaryContainer : c.card,
          borderRadius: BorderRadius.circular(HisaabRadius.chip),
          border: Border.all(color: selected ? c.primary : c.border),
        ),
        child: Text(
          label,
          style: s.labelM.copyWith(
            fontSize: 12,
            color: selected ? c.primary : c.textMuted,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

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
            Text('No transactions found', style: s.titleM),
            const SizedBox(height: 6),
            Text(
              'Try a different search or switch the filter back to All.',
              textAlign: TextAlign.center,
              style: s.bodyM.copyWith(color: c.textMuted),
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
    final ink = item.needsReview ? c.review : item.category.ink(c);
    final avatarBackground =
        item.needsReview ? c.reviewBg : ink.withValues(alpha: 0.16);
    final initial = item.needsReview || item.shopName.isEmpty
        ? '?'
        : item.shopName.substring(0, 1).toUpperCase();
    final amountColor = item.isIncome ? c.income : c.expense;

    return HisaabCard(
      radius: HisaabRadius.item,
      padding: const EdgeInsets.all(14),
      borderColor: item.needsReview ? c.review : null,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: avatarBackground,
              shape: BoxShape.circle,
            ),
            child: Text(initial, style: s.labelL.copyWith(color: ink)),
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
                style: s.labelL.copyWith(color: amountColor),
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