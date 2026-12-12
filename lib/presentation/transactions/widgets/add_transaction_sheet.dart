import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../common/hisaab_widgets.dart';
import '../transactions_view_model.dart';

/// Values collected by the Add Manual Expense sheet.
@immutable
class NewTransactionInput {
  const NewTransactionInput({
    required this.amount,
    required this.shopName,
    required this.itemName,
    required this.category,
    required this.date,
  });

  /// Positive whole rupees.
  final int amount;
  final String shopName;
  final String itemName;
  final TxCategory category;
  final DateTime date;
}

/// Opens the Add Manual Expense bottom sheet.
Future<void> showAddTransactionSheet(
  BuildContext context, {
  required ValueChanged<NewTransactionInput> onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => AddTransactionSheet(onSave: onSave),
  );
}

/// Title row with an optional subtitle and a round close button.
/// Shared by the Add, Review and Edit Limit sheets.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: s.titleL),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: s.caption.copyWith(color: c.textMuted)),
              ],
            ],
          ),
        ),
        Material(
          color: c.chip,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).pop(),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(Icons.close_rounded, size: 20, color: c.textMuted),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small field label used above inputs inside sheets.
class SheetFieldLabel extends StatelessWidget {
  const SheetFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: context.ts.labelM.copyWith(color: context.hc.textMuted),
      ),
    );
  }
}

/// Pill-shaped category chips (Food, Transport, Bills...).
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.categories = kExpenseCategories,
  });

  final TxCategory selected;
  final ValueChanged<TxCategory> onChanged;
  final List<TxCategory> categories;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final category in categories)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: category == selected ? c.primaryContainer : c.card,
                borderRadius: BorderRadius.circular(HisaabRadius.chip),
                border: Border.all(
                  color: category == selected ? c.primary : c.border,
                ),
              ),
              child: Text(
                category.label,
                style: s.labelM.copyWith(
                  color: category == selected ? c.primary : c.textMuted,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key, required this.onSave});

  final ValueChanged<NewTransactionInput> onSave;

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _shop = TextEditingController();
  final TextEditingController _item = TextEditingController();

  TxCategory _category = TxCategory.food;
  DateTime _date = DateTime.now();
  String? _amountError;
  String? _shopError;

  @override
  void dispose() {
    _amount.dispose();
    _shop.dispose();
    _item.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _save() {
    final amount =
        int.tryParse(_amount.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    final shop = _shop.text.trim();
    final amountError = amount > 0 ? null : 'Enter the amount you spent';
    final shopError = shop.isNotEmpty ? null : 'Add a shop name';
    setState(() {
      _amountError = amountError;
      _shopError = shopError;
    });
    if (amountError != null || shopError != null) return;

    final item = _item.text.trim();
    // HOOK: Connect to Riverpod provider (the caller inserts into SQLite)
    widget.onSave(
      NewTransactionInput(
        amount: amount,
        shopName: shop,
        itemName: item.isEmpty ? 'General expense' : item,
        category: _category,
        date: _date,
      ),
    );
    Navigator.of(context).pop();
  }

  InputDecoration _amountDecoration(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisaabRadius.item),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      prefixText: 'Rs. ',
      prefixStyle: Pkr.amountStyle(context, base: s.titleL, color: c.textMuted),
      hintText: '0',
      hintStyle: s.amount.copyWith(
        fontSize: 32,
        height: 1.2,
        color: c.textMuted.withValues(alpha: 0.45),
      ),
      errorText: _amountError,
      errorStyle: s.caption.copyWith(color: c.critical),
      filled: true,
      fillColor: c.chip,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      border: border(c.border, 1),
      enabledBorder: border(c.border, 1),
      focusedBorder: border(c.primary, 1.5),
      errorBorder: border(c.critical, 1),
      focusedErrorBorder: border(c.critical, 1.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHeader(title: 'Add Manual Expense'),
            const SizedBox(height: 16),
            const SheetFieldLabel('Amount'),
            TextField(
              controller: _amount,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: Pkr.amountStyle(
                context,
                base: s.amount.copyWith(fontSize: 32, height: 1.2),
              ),
              onChanged: (value) {
                final digits = value.replaceAll(RegExp(r'\D'), '');
                if (digits != value) {
                  _amount.value = TextEditingValue(
                    text: digits,
                    selection: TextSelection.collapsed(offset: digits.length),
                  );
                }
                if (_amountError != null) setState(() => _amountError = null);
              },
              decoration: _amountDecoration(context),
            ),
            const SizedBox(height: 14),
            const SheetFieldLabel('Shop name'),
            TextField(
              controller: _shop,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              style: s.bodyL,
              onChanged: (_) {
                if (_shopError != null) setState(() => _shopError = null);
              },
              decoration: HisaabInput.decoration(
                context,
                hint: 'e.g. Khaadi MM Alam',
                errorText: _shopError,
                prefixIcon: const Icon(Icons.storefront_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            const SheetFieldLabel('Custom item name'),
            TextField(
              controller: _item,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              style: s.bodyL,
              decoration: HisaabInput.decoration(
                context,
                hint: 'e.g. Eid shopping',
                prefixIcon: const Icon(Icons.link_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            const SheetFieldLabel('Category'),
            CategorySelector(
              selected: _category,
              onChanged: (value) => setState(() => _category = value),
            ),
            const SizedBox(height: 14),
            const SheetFieldLabel('Date'),
            Material(
              color: c.card,
              borderRadius: BorderRadius.circular(HisaabRadius.input),
              child: InkWell(
                borderRadius: BorderRadius.circular(HisaabRadius.input),
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(HisaabRadius.input),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 20,
                        color: c.textMuted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          DateFormat('EEE, d MMM y').format(_date),
                          style: s.bodyL,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: c.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            HisaabPrimaryButton(label: 'Save Expense', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
