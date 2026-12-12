import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/providers/database_providers.dart';
import '../../domain/models/app_settings.dart';
import '../budgets/budgets_screen.dart';
import '../common/hisaab_widgets.dart';
import '../settings/settings_screen.dart';
import '../transactions/transactions_view_model.dart';
import '../transactions/widgets/add_transaction_sheet.dart';

/// Reimagined Insights & Budgets screen:
/// 1. Interactive touch-scrubbable spending/cashflow chart with tooltips
/// 2. Monthly Budget & Safe-to-Spend card + interactive bottom sheet editor
/// 3. Ranked top-categories breakdown with animated progress bars & % share
class AnalyticsBudgetsScreen extends ConsumerWidget {
  const AnalyticsBudgetsScreen({super.key});

  void _editCategoryLimit(
    BuildContext context,
    WidgetRef ref,
    BudgetItem item,
  ) {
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

  Future<void> _openBudgetAndSafeToSpendEditor(
    BuildContext context,
    WidgetRef ref,
    BudgetsViewModel vm,
  ) async {
    final settings =
        ref.read(appSettingsStreamProvider).asData?.value ?? const AppSettings();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _MonthlyBudgetSafeSpendSheet(
        initialBudget: settings.monthlyBudget,
        initialFixedBills: settings.fixedBills,
        spentThisMonth: vm.overall.spent,
        daysLeft: vm.daysLeft,
        onSave: (budget, fixedBills) async {
          final current =
              ref.read(appSettingsStreamProvider).asData?.value ?? settings;
          await ref.read(transactionRepositoryProvider).updateSettings(
                current.copyWith(
                  monthlyBudget: budget,
                  fixedBills: fixedBills,
                ),
              );
          if (context.mounted) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Monthly budget & fixed bills saved'),
                ),
              );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hc;
    final s = context.ts;
    final vm = ref.watch(budgetsProvider);
    final transactions = ref.watch(transactionsProvider);
    final settings =
        ref.watch(appSettingsStreamProvider).asData?.value ?? const AppSettings();

    final overall = vm.overall;
    final safePerDay = ((settings.monthlyBudget -
                overall.spent -
                settings.fixedBills) /
            vm.daysLeft)
        .floor();

    // Rank categories by spending descending, keeping all categories visible.
    final ranked = List<BudgetItem>.from(vm.categories)
      ..sort((a, b) => b.spent.compareTo(a.spent));
    final totalCategorySpend =
        ranked.fold<int>(0, (sum, item) => sum + item.spent);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Insights & Budgets', style: s.headline),
                  Text(
                    DateFormat('MMMM y').format(DateTime.now()),
                    style: s.caption.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ),
            HisaabPill(
              label: '${vm.daysLeft}d left',
              background: c.primaryContainer,
              foreground: c.primary,
              icon: Icons.calendar_today_rounded,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _CashflowScrubCard(transactions: transactions),
        const SizedBox(height: 16),
        _BudgetSafeSpendCard(
          overall: overall,
          fixedBills: settings.fixedBills,
          safePerDay: safePerDay,
          onEdit: () => _openBudgetAndSafeToSpendEditor(context, ref, vm),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text('Top spending categories', style: s.titleM)),
            Text(
              '${ranked.length} tracked',
              style: s.caption.copyWith(color: c.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < ranked.length; i++) ...[
          _RankedCategoryCard(
            rank: i + 1,
            budget: ranked[i],
            sharePercent: totalCategorySpend <= 0
                ? 0
                : ((ranked[i].spent / totalCategorySpend) * 100).round(),
            onTap: () => _editCategoryLimit(context, ref, ranked[i]),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

enum _ChartWindow { week, month }

class _CashflowScrubCard extends StatefulWidget {
  const _CashflowScrubCard({required this.transactions});

  final List<TransactionItem> transactions;

  @override
  State<_CashflowScrubCard> createState() => _CashflowScrubCardState();
}

class _CashflowScrubCardState extends State<_CashflowScrubCard> {
  _ChartWindow _window = _ChartWindow.week;
  int? _touchedIndex;

  List<({String label, int spent, int income})> _buildPoints() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (_window == _ChartWindow.week) {
      return List.generate(7, (index) {
        final day = today.subtract(Duration(days: 6 - index));
        var spent = 0;
        var income = 0;
        for (final tx in widget.transactions) {
          if (tx.dateTime.year == day.year &&
              tx.dateTime.month == day.month &&
              tx.dateTime.day == day.day) {
            if (tx.amount < 0) {
              spent += tx.amount.abs();
            } else {
              income += tx.amount;
            }
          }
        }
        return (
          label: DateFormat('EEE').format(day),
          spent: spent,
          income: income,
        );
      });
    }

    // 4 weeks of current month
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    return List.generate(4, (bucket) {
      final startDay = bucket * 7 + 1;
      final endDay = bucket == 3 ? daysInMonth : (bucket + 1) * 7;
      var spent = 0;
      var income = 0;
      for (final tx in widget.transactions) {
        if (tx.dateTime.year == now.year &&
            tx.dateTime.month == now.month &&
            tx.dateTime.day >= startDay &&
            tx.dateTime.day <= endDay) {
          if (tx.amount < 0) {
            spent += tx.amount.abs();
          } else {
            income += tx.amount;
          }
        }
      }
      return (
        label: 'W${bucket + 1}',
        spent: spent,
        income: income,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final points = _buildPoints();
    final activeIndex =
        (_touchedIndex != null && _touchedIndex! < points.length)
            ? _touchedIndex!
            : points.length - 1;
    final active = points[activeIndex];
    final maxSpent = points.fold<int>(0, (m, p) => p.spent > m ? p.spent : m);
    final totalSpent = points.fold<int>(0, (sum, p) => sum + p.spent);
    final totalIncome = points.fold<int>(0, (sum, p) => sum + p.income);

    return HisaabCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cashflow & Spending', style: s.labelL),
                    const SizedBox(height: 2),
                    Text(
                      'Drag or tap bars to inspect',
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              SegmentedButton<_ChartWindow>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: WidgetStatePropertyAll(
                    s.caption.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                segments: const [
                  ButtonSegment(value: _ChartWindow.week, label: Text('7D')),
                  ButtonSegment(value: _ChartWindow.month, label: Text('1M')),
                ],
                selected: {_window},
                onSelectionChanged: (sel) => setState(() {
                  _window = sel.first;
                  _touchedIndex = null;
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: c.chip,
              borderRadius: BorderRadius.circular(HisaabRadius.input),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${active.label} spend',
                        style: s.caption.copyWith(color: c.textMuted),
                      ),
                      Text(
                        Pkr.format(active.spent),
                        style: Pkr.amountStyle(
                          context,
                          base: s.titleM,
                          color: c.text,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Period in / out',
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                    Text(
                      '+${Pkr.compact(totalIncome)} / −${Pkr.compact(totalSpent)}',
                      style: Pkr.amountStyle(
                        context,
                        base: s.labelM,
                        color: c.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 168,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                minY: 0,
                maxY: maxSpent <= 0 ? 1000.0 : maxSpent * 1.15,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => c.card,
                    tooltipBorder: BorderSide(color: c.primary),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final p = points[group.x];
                      return BarTooltipItem(
                        '${p.label}\n${Pkr.format(p.spent)}',
                        Pkr.amountStyle(
                          context,
                          base: s.caption,
                          color: c.text,
                        ),
                      );
                    },
                  ),
                  touchCallback: (event, response) {
                    if (!event.isInterestedForInteractions ||
                        response?.spot == null) {
                      return;
                    }
                    final idx = response!.spot!.touchedBarGroupIndex;
                    if (idx != _touchedIndex) {
                      HapticFeedback.selectionClick();
                      setState(() => _touchedIndex = idx);
                    }
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        final isSelected = idx == activeIndex;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            points[idx].label,
                            style: s.overline.copyWith(
                              color: isSelected ? c.primary : c.textMuted,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < points.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].spent.toDouble(),
                          width: _window == _ChartWindow.week ? 26 : 42,
                          color: i == activeIndex
                              ? c.primary
                              : c.primary.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetSafeSpendCard extends StatelessWidget {
  const _BudgetSafeSpendCard({
    required this.overall,
    required this.fixedBills,
    required this.safePerDay,
    required this.onEdit,
  });

  final BudgetItem overall;
  final int fixedBills;
  final int safePerDay;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final levelColor = switch (overall.level) {
      BudgetLevel.onTrack => c.income,
      BudgetLevel.warning => c.warning,
      BudgetLevel.critical => c.critical,
    };

    return HisaabCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly Budget & Safe-to-Spend',
                  style: s.labelL,
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: Icon(Icons.tune_rounded, size: 16, color: c.primary),
                label: Text(
                  'Edit',
                  style: s.labelM.copyWith(color: c.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly limit',
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                    Text(
                      Pkr.format(overall.limit),
                      style: Pkr.amountStyle(context, base: s.titleL),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: BorderRadius.circular(HisaabRadius.input),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Safe / day',
                      style: s.caption.copyWith(color: c.primary),
                    ),
                    Text(
                      Pkr.format(safePerDay),
                      style: Pkr.amountStyle(
                        context,
                        base: s.labelL,
                        color: c.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: c.chip)),
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    tween: Tween<double>(
                      begin: 0,
                      end: overall.ratio.clamp(0.0, 1.0),
                    ),
                    builder: (context, value, _) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: ColoredBox(color: levelColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Spent ${Pkr.format(overall.spent)} (${overall.percent}%)',
                  style: s.caption.copyWith(color: c.textMuted),
                ),
              ),
              Text(
                'Fixed bills ${Pkr.format(fixedBills)}',
                style: s.caption.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RankedCategoryCard extends StatelessWidget {
  const _RankedCategoryCard({
    required this.rank,
    required this.budget,
    required this.sharePercent,
    required this.onTap,
  });

  final int rank;
  final BudgetItem budget;
  final int sharePercent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final category = budget.category ?? TxCategory.food;
    final ink = category.ink(c);
    final levelColor = switch (budget.level) {
      BudgetLevel.onTrack => c.income,
      BudgetLevel.warning => c.warning,
      BudgetLevel.critical => c.critical,
    };

    return HisaabCard(
      padding: const EdgeInsets.all(14),
      borderColor: budget.level == BudgetLevel.onTrack ? null : levelColor,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.chip,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#$rank',
                  style: s.overline.copyWith(
                    color: c.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(category.icon, size: 18, color: ink),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(budget.name, style: s.labelL),
                    Text(
                      '$sharePercent% of monthly spend',
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Pkr.format(budget.spent),
                    style: Pkr.amountStyle(context, base: s.labelL),
                  ),
                  Text(
                    'of ${Pkr.format(budget.limit)}',
                    style: s.caption.copyWith(color: c.textMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: c.chip)),
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    tween: Tween<double>(
                      begin: 0,
                      end: budget.ratio.clamp(0.0, 1.0),
                    ),
                    builder: (context, value, _) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: ColoredBox(color: levelColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyBudgetSafeSpendSheet extends StatefulWidget {
  const _MonthlyBudgetSafeSpendSheet({
    required this.initialBudget,
    required this.initialFixedBills,
    required this.spentThisMonth,
    required this.daysLeft,
    required this.onSave,
  });

  final int initialBudget;
  final int initialFixedBills;
  final int spentThisMonth;
  final int daysLeft;
  final Future<void> Function(int budget, int fixedBills) onSave;

  @override
  State<_MonthlyBudgetSafeSpendSheet> createState() =>
      _MonthlyBudgetSafeSpendSheetState();
}

class _MonthlyBudgetSafeSpendSheetState
    extends State<_MonthlyBudgetSafeSpendSheet> {
  late final TextEditingController _budgetCtl;
  late final TextEditingController _billsCtl;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _budgetCtl = TextEditingController(text: widget.initialBudget.toString());
    _billsCtl =
        TextEditingController(text: widget.initialFixedBills.toString());
  }

  @override
  void dispose() {
    _budgetCtl.dispose();
    _billsCtl.dispose();
    super.dispose();
  }

  int _parse(TextEditingController ctl) =>
      int.tryParse(ctl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  Future<void> _save() async {
    final budget = _parse(_budgetCtl);
    final bills = _parse(_billsCtl);
    if (budget <= 0) {
      setState(() => _error = 'Monthly budget must be greater than Rs. 0');
      return;
    }
    setState(() => _saving = true);
    await widget.onSave(budget, bills);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final budget = _parse(_budgetCtl);
    final bills = _parse(_billsCtl);
    final previewSafe =
        ((budget - widget.spentThisMonth - bills) / widget.daysLeft).floor();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHeader(
              title: 'Monthly Budget & Safe-to-Spend',
              subtitle: 'Updates your daily limit across Dashboard & Budgets',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: BorderRadius.circular(HisaabRadius.item),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Live Safe-to-Spend preview',
                          style: s.caption.copyWith(color: c.primary),
                        ),
                        Text(
                          '${Pkr.format(previewSafe)} / day',
                          style: Pkr.amountStyle(
                            context,
                            base: s.titleL,
                            color: c.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${widget.daysLeft}d left',
                    style: s.labelM.copyWith(color: c.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Monthly budget (PKR)', style: s.labelM),
            const SizedBox(height: 6),
            TextField(
              controller: _budgetCtl,
              keyboardType: TextInputType.number,
              style: Pkr.amountStyle(context, base: s.titleL),
              onChanged: (_) => setState(() => _error = null),
              decoration: HisaabInput.decoration(
                context,
                hint: '80000',
                errorText: _error,
                prefixIcon: const Icon(Icons.account_balance_wallet_rounded),
              ),
            ),
            const SizedBox(height: 14),
            Text('Fixed monthly bills (rent, utilities)', style: s.labelM),
            const SizedBox(height: 6),
            TextField(
              controller: _billsCtl,
              keyboardType: TextInputType.number,
              style: Pkr.amountStyle(context, base: s.titleL),
              onChanged: (_) => setState(() {}),
              decoration: HisaabInput.decoration(
                context,
                hint: '12000',
                prefixIcon: const Icon(Icons.receipt_long_rounded),
              ),
            ),
            const SizedBox(height: 20),
            HisaabPrimaryButton(
              label: 'Save Budget & Recalculate',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
