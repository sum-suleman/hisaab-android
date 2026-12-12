import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../common/hisaab_widgets.dart';
import '../transactions_view_model.dart';
import 'add_transaction_sheet.dart';

/// Values collected by the Review & Permanent Shop Naming sheet.
@immutable
class ReviewResult {
  const ReviewResult({
    required this.shopName,
    required this.itemName,
    required this.category,
    required this.permanentlyName,
  });

  final String shopName;
  final String itemName;
  final TxCategory category;

  /// When true, every future alert with the same bank string is saved under
  /// [shopName] and [category] automatically.
  final bool permanentlyName;
}

/// Opens the Review & Permanent Shop Naming bottom sheet.
Future<void> showReviewTransactionSheet(
  BuildContext context, {
  required TransactionItem transaction,
  required ValueChanged<ReviewResult> onSubmit,
  VoidCallback? onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => ReviewTransactionSheet(
      transaction: transaction,
      onSubmit: onSubmit,
      onDelete: onDelete,
    ),
  );
}

class ReviewTransactionSheet extends StatefulWidget {
  const ReviewTransactionSheet({
    super.key,
    required this.transaction,
    required this.onSubmit,
    this.onDelete,
  });

  final TransactionItem transaction;
  final ValueChanged<ReviewResult> onSubmit;
  final VoidCallback? onDelete;

  @override
  State<ReviewTransactionSheet> createState() => _ReviewTransactionSheetState();
}

class _ReviewTransactionSheetState extends State<ReviewTransactionSheet> {
  late final TextEditingController _item;
  late final TextEditingController _shop;
  late TxCategory _category;
  late bool _permanent;
  String? _shopError;

  TransactionItem get _tx => widget.transaction;

  @override
  void initState() {
    super.initState();
    final unlabeled = _tx.itemName == 'Unlabeled Item';
    _item = TextEditingController(text: unlabeled ? '' : _tx.itemName);
    _shop = TextEditingController(text: _tx.needsReview ? '' : _tx.shopName);
    _category = _tx.category == TxCategory.income
        ? TxCategory.food
        : _tx.category;
    _permanent = _tx.rawBankString != null;
  }

  @override
  void dispose() {
    _item.dispose();
    _shop.dispose();
    super.dispose();
  }

  void _submit() {
    final shop = _shop.text.trim();
    if (shop.isEmpty) {
      setState(() => _shopError = 'Add a clean shop name');
      return;
    }
    final item = _item.text.trim();
    // HOOK: Connect to Riverpod provider (the caller updates SQLite + alias rule)
    widget.onSubmit(
      ReviewResult(
        shopName: shop,
        itemName: item.isEmpty ? 'Unlabeled Item' : item,
        category: _category,
        permanentlyName: _permanent && _tx.rawBankString != null,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final raw = _tx.rawBankString;
    final timestamp =
        '${transactionDayLabel(_tx.dateTime)}, ${DateFormat('h:mm a').format(_tx.dateTime)}';

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHeader(title: 'Review Transaction'),
            const SizedBox(height: 16),
            if (raw != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.reviewBg,
                  borderRadius: BorderRadius.circular(HisaabRadius.item),
                  border: Border.all(color: c.review.withValues(alpha: 0.7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 14,
                          color: c.review,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _tx.needsReview
                                ? 'ORIGINAL BANK STRING · LOW CONFIDENCE'
                                : 'ORIGINAL BANK STRING',
                            style: s.overline.copyWith(
                              color: c.review,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(raw, style: s.titleL),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        style: s.caption.copyWith(color: c.textMuted),
                        children: [
                          TextSpan(text: '${_tx.sourceLabel} · '),
                          TextSpan(
                            text: Pkr.signed(_tx.amount),
                            style: Pkr.amountStyle(
                              context,
                              base: s.caption,
                              color: c.textMuted,
                            ),
                          ),
                          TextSpan(text: ' · $timestamp'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            const SheetFieldLabel('Custom item name'),
            TextField(
              controller: _item,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              style: s.bodyL,
              decoration: HisaabInput.decoration(
                context,
                hint: 'e.g. Team lunch',
                prefixIcon: const Icon(Icons.link_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            const SheetFieldLabel('Clean shop name'),
            TextField(
              controller: _shop,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              style: s.bodyL,
              onChanged: (_) {
                if (_shopError != null) setState(() => _shopError = null);
              },
              decoration: HisaabInput.decoration(
                context,
                hint: 'e.g. Bundu Khan Restaurant',
                errorText: _shopError,
                prefixIcon: const Icon(Icons.storefront_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            const SheetFieldLabel('Category'),
            CategorySelector(
              selected: _category,
              onChanged: (value) => setState(() => _category = value),
            ),
            if (raw != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: BorderRadius.circular(HisaabRadius.item),
                  border: Border.all(color: c.primary, width: 1.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Permanently name this shop',
                            style: s.labelM.copyWith(
                              color: c.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Future alerts from $raw will automatically save under this shop name & category',
                            style: s.caption.copyWith(color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _permanent,
                      onChanged: (value) => setState(() => _permanent = value),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            HisaabPrimaryButton(
              label: _permanent && raw != null ? 'Save & Apply' : 'Save',
              onPressed: _submit,
            ),
            if (widget.onDelete != null) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onDelete!();
                },
                style: TextButton.styleFrom(foregroundColor: c.expense),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Delete transaction'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
