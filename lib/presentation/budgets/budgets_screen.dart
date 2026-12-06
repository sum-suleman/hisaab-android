import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import 'dart:async';

import '../../data/providers/database_providers.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/category_budget.dart';
import '../settings/settings_screen.dart';

import '../common/hisaab_widgets.dart';
import '../transactions/transactions_view_model.dart';
import '../transactions/widgets/add_transaction_sheet.dart';

/// Where a budget stands: green (<80%), amber (80% warning), red (100% limit).
enum BudgetLevel { onTrack, warning, critical }

@immutable
class BudgetItem {
  const BudgetItem({
    required this.id,
    required this.name,
    required this.limit,
    required this.spent,
    this.category,
    this.warnAt80 = true,
    this.alertAt100 = true,
  });

  final String id;
  final String name;

  /// Null for the overall monthly limit.
  final TxCategory? category;
  final int limit;
  final int spent;
  final bool warnAt80;
  final bool alertAt100;

  double get ratio => limit <= 0 ? 0 : spent / limit;
  int get percent => (ratio * 100).round();
  int get remaining => limit - spent;

  BudgetLevel get level {
    if (ratio >= 1) return BudgetLevel.critical;
    if (ratio >= 0.8) return BudgetLevel.warning;
    return BudgetLevel.onTrack;
  }

  BudgetItem copyWith({int? limit, bool? warnAt80, bool? alertAt100}) {
    return BudgetItem(
      id: id,
      name: name,
      category: category,
      limit: limit ?? this.limit,
      spent: spent,
      warnAt80: warnAt80 ?? this.warnAt80,
      alertAt100: alertAt100 ?? this.alertAt100,
    );
  }
}

@immutable
class BudgetsViewModel {
  const BudgetsViewModel({
    required this.overall,
    required this.categories,
    required this.daysLeft,
  });

  final BudgetItem overall;
  final List<BudgetItem> categories;
  final int daysLeft;

  BudgetsViewModel copyWith({
    BudgetItem? overall,
    List<BudgetItem>? categories,
  }) {
    return BudgetsViewModel(
      overall: overall ?? this.overall,
      categories: categories ?? this.categories,
      daysLeft: daysLeft,
    );
  }
}

/// Result of the Edit Limit sheet.
@immutable
class BudgetLimitUpdate {
  const BudgetLimitUpdate({
    required this.limit,
    required this.warnAt80,
    required this.alertAt100,
  });

  final int limit;
  final bool warnAt80;
  final bool alertAt100;
}

final _categoryBudgetsStreamProvider =
    StreamProvider<List<CategoryBudget>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchCategoryBudgets();
});

class BudgetsNotifier extends Notifier<BudgetsViewModel> {
  static const Map<TxCategory, int> _fallbackLimits = {
    TxCategory.food: 20000,
    TxCategory.transport: 10000,
    TxCategory.bills: 15000,
    TxCategory.shopping: 12000,
    TxCategory.health: 8000,
    TxCategory.education: 10000,
  };

  final Map<String, ({bool warnAt80, bool alertAt100})> _alertPrefs = {};

  @override
  BudgetsViewModel build() {
    final now = DateTime.now();
    final totalDaysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysLeft = (totalDaysInMonth - now.day).clamp(1, totalDaysInMonth);

    final settings =
        ref.watch(appSettingsStreamProvider).asData?.value ?? const AppSettings();
    final transactions = ref.watch(transactionsProvider);
    final budgetRows =
        ref.watch(_categoryBudgetsStreamProvider).asData?.value ??
            const <CategoryBudget>[];

    final limitByCategory = <TxCategory, int>{
      for (final row in budgetRows)
        TxCategoryX.fromDomain(row.category): row.monthlyLimit,
    };

    final spentByCategory = <TxCategory, int>{
      for (final cat in kExpenseCategories) cat: 0,
    };

    var totalSpent = 0;
    for (final tx in transactions) {
      if (tx.amount < 0 &&
          tx.dateTime.year == now.year &&
          tx.dateTime.month == now.month) {
        final absAmount = tx.amount.abs();
        totalSpent += absAmount;
        if (spentByCategory.containsKey(tx.category)) {
          spentByCategory[tx.category] =
              (spentByCategory[tx.category] ?? 0) + absAmount;
        }
      }
    }

    final overallPrefs =
        _alertPrefs['overall'] ?? (warnAt80: true, alertAt100: true);

    final categoryItems = <BudgetItem>[
      for (final cat in kExpenseCategories)
        BudgetItem(
          id: cat.name,
          name: cat.budgetName,
          category: cat,
          limit: limitByCategory[cat] ?? _fallbackLimits[cat] ?? 10000,
          spent: spentByCategory[cat] ?? 0,
          warnAt80: (_alertPrefs[cat.name]?.warnAt80) ?? true,
          alertAt100: (_alertPrefs[cat.name]?.alertAt100) ?? true,
        ),
    ];

    return BudgetsViewModel(
      daysLeft: daysLeft,
      overall: BudgetItem(
        id: 'overall',
        name: 'Overall',
        limit: settings.monthlyBudget,
        spent: totalSpent,
        warnAt80: overallPrefs.warnAt80,
        alertAt100: overallPrefs.alertAt100,
      ),
      categories: categoryItems,
    );
  }

  void updateLimit({
    required String id,
    required int limit,
    required bool warnAt80,
    required bool alertAt100,
  }) {
    _alertPrefs[id] = (warnAt80: warnAt80, alertAt100: alertAt100);
    final repo = ref.read(transactionRepositoryProvider);
    if (id == 'overall') {
      final currentSettings =
          ref.read(appSettingsStreamProvider).asData?.value ??
              const AppSettings();
      unawaited(
        repo.updateSettings(currentSettings.copyWith(monthlyBudget: limit)),
      );
      return;
    }

    final match = kExpenseCategories.where((c) => c.name == id).firstOrNull;
    if (match != null) {
      unawaited(
        repo.saveCategoryBudget(
          CategoryBudget(
            category: match.toDomain(),
            monthlyLimit: limit,
            isFixedBill: match == TxCategory.bills,
            updatedAt: DateTime.now(),
          ),
        ),
      );
    }
  }
}

final budgetsProvider = NotifierProvider<BudgetsNotifier, BudgetsViewModel>(
  BudgetsNotifier.new,
);

Color _levelColor(HisaabColors c, BudgetLevel level) => switch (level) {
      BudgetLevel.onTrack => c.income,
      BudgetLevel.warning => c.warning,
      BudgetLevel.critical => c.critical,
    };

/// Budgets tab: overall monthly limit + per-category progress cards.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  void _edit(BuildContext context, WidgetRef ref, BudgetItem item) {
    showEditLimitSheet(
      context,
      budget: item,
      onSave: (update) {
        ref.read(budgetsProvider.notifier).updateLimit(
              id: item.id,
              limit: update.limit,
              warnAt80: update.warnAt80,
              alertAt100: update.alertAt100,
            );
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('${item.name} limit updated')),
          );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hc;
    final s = context.ts;
    final vm = ref.watch(budgetsProvider);
    final overall = vm.overall;
    final overallColor = _levelColor(c, overall.level);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Row(
          children: [
            Expanded(child: Text('Budgets', style: s.headline)),
            Text(
              DateFormat('MMM y').format(DateTime.now()),
              style: s.labelM.copyWith(color: c.primary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        HisaabCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Overall monthly limit',
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _edit(context, ref, overall),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Edit limit',
                        style: s.labelM.copyWith(color: c.primary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    Pkr.format(overall.limit),
                    style: s.amount.copyWith(fontSize: 32, height: 1.2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '· ${vm.daysLeft} days left',
                    style: s.caption.copyWith(color: c.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _BudgetBar(ratio: overall.ratio, color: overallColor),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Spent ${Pkr.format(overall.spent)} (${overall.percent}%)',
                      style: s.labelM.copyWith(fontSize: 12),
                    ),
                  ),
                  Text(
                    'Left ${Pkr.format(overall.remaining < 0 ? 0 : overall.remaining)}',
                    style: s.caption.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text('Category budgets', style: s.titleM)),
            Text(
              '${vm.categories.length} categories',
              style: s.caption.copyWith(color: c.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final item in vm.categories) ...[
          BudgetProgressCard(
            budget: item,
            onTap: () => _edit(context, ref, item),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Animated rounded progress bar shared by the overall and category cards.
class _BudgetBar extends StatelessWidget {
  const _BudgetBar({required this.ratio, required this.color});

  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: SizedBox(
        height: 10,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: c.chip)),
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              tween: Tween<double>(begin: 0, end: ratio.clamp(0.0, 1.0)),
              builder: (context, value, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: ColoredBox(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// BudgetProgressCard: normal (<80%), amber warning (80%) or red limit (100%).
class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({super.key, required this.budget, this.onTap});

  final BudgetItem budget;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final level = budget.level;
    final color = _levelColor(c, level);
    final category = budget.category ?? TxCategory.food;
    final ink = category.ink(c);
    final remaining = budget.remaining;

    final status = switch (level) {
      BudgetLevel.onTrack => '${Pkr.format(remaining)} left · on track',
      BudgetLevel.warning => '80% warning · ${Pkr.format(remaining)} left',
      BudgetLevel.critical => remaining < 0
          ? 'Over by ${Pkr.format(-remaining)}'
          : 'Limit reached · Rs. 0 left',
    };

    return HisaabCard(
      padding: const EdgeInsets.all(16),
      borderColor: level == BudgetLevel.onTrack ? null : color,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(category.icon, size: 20, color: ink),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(budget.name, style: s.labelL)),
              Text('${budget.percent}%', style: s.labelL.copyWith(color: color)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${Pkr.format(budget.spent)} of ${Pkr.format(budget.limit)}',
            style: s.bodyM.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: 8),
          _BudgetBar(ratio: budget.ratio, color: color),
          const SizedBox(height: 8),
          Text(status, style: s.caption.copyWith(color: color)),
        ],
      ),
    );
  }
}

/// Opens the Edit Limit bottom sheet (used for the overall limit and for
/// each category budget).
Future<void> showEditLimitSheet(
  BuildContext context, {
  required BudgetItem budget,
  required ValueChanged<BudgetLimitUpdate> onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _EditLimitSheet(budget: budget, onSave: onSave),
  );
}

class _EditLimitSheet extends StatefulWidget {
  const _EditLimitSheet({required this.budget, required this.onSave});

  final BudgetItem budget;
  final ValueChanged<BudgetLimitUpdate> onSave;

  @override
  State<_EditLimitSheet> createState() => _EditLimitSheetState();
}

class _EditLimitSheetState extends State<_EditLimitSheet> {
  late final TextEditingController _limit;
  late bool _warn;
  late bool _alert;
  String? _error;

  @override
  void initState() {
    super.initState();
    _limit = TextEditingController(text: widget.budget.limit.toString());
    _warn = widget.budget.warnAt80;
    _alert = widget.budget.alertAt100;
  }

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  int get _parsed => int.tryParse(_limit.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  void _bump(int amount) {
    final next = (_parsed + amount).toString();
    setState(() {
      _limit.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
      _error = null;
    });
  }

  void _save() {
    final value = _parsed;
    if (value <= 0) {
      setState(() => _error = 'Enter a limit greater than Rs. 0');
      return;
    }
    // HOOK: Connect to Riverpod provider (the caller persists the new limit)
    widget.onSave(
      BudgetLimitUpdate(limit: value, warnAt80: _warn, alertAt100: _alert),
    );
    Navigator.of(context).pop();
  }

  Widget _toggleRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final c = context.hc;
    final s = context.ts;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: s.labelM),
                Text(subtitle, style: s.caption.copyWith(color: c.textMuted)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final budget = widget.budget;
    final isOverall = budget.category == null;
    final limit = _parsed;
    final warnAt = (limit * 0.8).round();

    OutlineInputBorder border(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(HisaabRadius.item),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: isOverall ? 'Edit Monthly Limit' : 'Edit Limit',
              subtitle: '${budget.name} · ${Pkr.format(budget.spent)} spent so far',
            ),
            const SizedBox(height: 16),
            const SheetFieldLabel('Monthly limit'),
            TextField(
              controller: _limit,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: s.amount.copyWith(fontSize: 32, height: 1.2),
              onChanged: (value) {
                final digits = value.replaceAll(RegExp(r'\D'), '');
                if (digits != value) {
                  _limit.value = TextEditingValue(
                    text: digits,
                    selection: TextSelection.collapsed(offset: digits.length),
                  );
                }
                setState(() => _error = null);
              },
              decoration: InputDecoration(
                prefixText: 'Rs. ',
                prefixStyle: s.titleL.copyWith(color: c.textMuted),
                errorText: _error,
                errorStyle: s.caption.copyWith(color: c.critical),
                filled: true,
                fillColor: c.chip,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                border: border(c.border, 1),
                enabledBorder: border(c.border, 1),
                focusedBorder: border(c.primary, 1.5),
                errorBorder: border(c.critical, 1),
                focusedErrorBorder: border(c.critical, 1.5),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final amount in const <int>[500, 1000, 2000])
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _bump(amount),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(HisaabRadius.chip),
                        border: Border.all(color: c.border),
                      ),
                      child: Text(
                        '+ ${Pkr.format(amount)}',
                        style: s.labelM.copyWith(color: c.textMuted),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: c.chip,
                borderRadius: BorderRadius.circular(HisaabRadius.item),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  _toggleRow(
                    icon: Icons.notifications_active_rounded,
                    color: c.warning,
                    title: 'Amber warning at 80%',
                    subtitle: '${Pkr.format(warnAt)} of ${Pkr.format(limit)}',
                    value: _warn,
                    onChanged: (value) => setState(() => _warn = value),
                  ),
                  Divider(color: c.border),
                  _toggleRow(
                    icon: Icons.notification_important_rounded,
                    color: c.critical,
                    title: 'Red alert at 100%',
                    subtitle: 'Notify when limit is reached',
                    value: _alert,
                    onChanged: (value) => setState(() => _alert = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            HisaabPrimaryButton(label: 'Save Limit', onPressed: _save),
          ],
        ),
      ),
    );
  }
}