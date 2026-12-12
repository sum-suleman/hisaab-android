import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../common/hisaab_widgets.dart';
import 'dashboard_view_model.dart';

/// Dashboard tab body: Safe-to-Spend hero, export bar, analytics charts,
/// forecast and unusual-spending alert. The top bar (avatar, greeting,
/// quick Export) lives in MainScreen.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // HOOK: Connect to Riverpod provider (dashboardViewModelProvider)
    final vm = ref.watch(dashboardViewModelProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        SafeToSpendHeroCard(vm: vm),
        const SizedBox(height: 20),
        const _ExportBar(),
        const SizedBox(height: 24),
        const HisaabSectionTitle(
          title: 'Spending analytics',
          trailing: 'This month',
        ),
        const SizedBox(height: 12),
        _CategoryDonutCard(vm: vm),
        const SizedBox(height: 12),
        _WeekBarCard(vm: vm),
        const SizedBox(height: 24),
        const HisaabSectionTitle(title: 'Forecast & alerts'),
        const SizedBox(height: 12),
        _ForecastCard(vm: vm),
        if (vm.alert != null) ...[
          const SizedBox(height: 12),
          _AlertBanner(alert: vm.alert!),
        ],
      ],
    );
  }
}

/// "Safe to Spend Today" hero with an expandable formula card.
class SafeToSpendHeroCard extends StatefulWidget {
  const SafeToSpendHeroCard({super.key, required this.vm});

  final DashboardViewModel vm;

  @override
  State<SafeToSpendHeroCard> createState() => _SafeToSpendHeroCardState();
}

class _SafeToSpendHeroCardState extends State<SafeToSpendHeroCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final vm = widget.vm;
    final fg = c.onPrimary;
    final radius = BorderRadius.circular(HisaabRadius.hero);

    return Container(
      decoration: BoxDecoration(
        color: c.primary,
        borderRadius: radius,
        boxShadow: HisaabShadows.glow(c.primary),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.24),
                      Colors.white.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.6],
                  ),
                ),
              ),
            ),
            Positioned(
              top: -70,
              right: -80,
              child: _Disc(size: 190, alpha: 0.08),
            ),
            Positioned(
              top: 40,
              right: -70,
              child: _Disc(size: 110, alpha: 0.06),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Safe to Spend Today',
                          style: s.bodyL.copyWith(
                            color: fg.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      HisaabPill(
                        label: '${vm.daysLeft} days left',
                        background: fg.withValues(alpha: 0.2),
                        foreground: fg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        Pkr.format(vm.safeToSpendPerDay),
                        style: s.amount.copyWith(color: fg),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '/ day',
                        style: s.titleM.copyWith(
                          color: fg.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your daily limit after budget, spending and fixed bills',
                    style: s.caption.copyWith(color: fg.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'How is this calculated?',
                            style: s.labelM.copyWith(color: fg),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _expanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 18,
                            color: fg,
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _expanded
                        ? Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: fg.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '(Monthly Budget ${Pkr.format(vm.monthlyBudget)} − Spent ${Pkr.format(vm.spentThisMonth)} − Fixed Bills ${Pkr.format(vm.fixedBills)}) ÷ ${vm.daysLeft} days',
                                  style: s.bodyM.copyWith(color: fg),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '= ${Pkr.format(vm.safeToSpendPerDay)} / day',
                                  style: s.labelM.copyWith(
                                    color: fg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      ),
    );
  }
}

/// Always-accessible export bar: CSV, Excel (.xlsx), Google Drive.
class _ExportBar extends StatelessWidget {
  const _ExportBar();

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Export & backup', style: s.labelM.copyWith(color: c.textMuted)),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < ExportFormat.values.length; i++) ...[
              Expanded(child: _ExportChip(format: ExportFormat.values[i])),
              if (i < ExportFormat.values.length - 1) const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    );
  }
}

class _ExportChip extends StatelessWidget {
  const _ExportChip({required this.format});

  final ExportFormat format;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final shape = BorderRadius.circular(HisaabRadius.item);
    return Material(
      color: c.primaryContainer,
      borderRadius: shape,
      child: InkWell(
        borderRadius: shape,
        onTap: () => triggerExport(context, format),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(format.icon, size: 22, color: c.primary),
                const SizedBox(height: 8),
                Text(
                  format.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: s.labelM.copyWith(fontSize: 12, color: c.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryDonutCard extends StatelessWidget {
  const _CategoryDonutCard({required this.vm});

  final DashboardViewModel vm;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return HisaabCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('By category', style: s.labelL),
          const SizedBox(height: 14),
          Row(
            children: [
              SizedBox(
                width: 124,
                height: 124,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 42,
                        startDegreeOffset: -90,
                        borderData: FlBorderData(show: false),
                        pieTouchData: PieTouchData(enabled: false),
                        sections: vm.spentThisMonth <= 0
                            ? [
                                PieChartSectionData(
                                  value: 1,
                                  color: c.chip,
                                  radius: 20,
                                  showTitle: false,
                                ),
                              ]
                            : [
                                for (final category in vm.categories)
                                  if (category.amount > 0)
                                    PieChartSectionData(
                                      value: category.amount.toDouble(),
                                      color: category.color,
                                      radius: 20,
                                      showTitle: false,
                                    ),
                              ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Spent',
                          style: s.caption.copyWith(color: c.textMuted),
                        ),
                        Text(
                          Pkr.format(vm.spentThisMonth),
                          style: s.labelM,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    for (final category in vm.categories)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: category.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(category.name, style: s.bodyM),
                            ),
                            Text(Pkr.format(category.amount), style: s.labelM),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeekBarCard extends StatelessWidget {
  const _WeekBarCard({required this.vm});

  final DashboardViewModel vm;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final days = vm.lastSevenDays;
    final maxAmount = days.fold<int>(0, (m, d) => d.amount > m ? d.amount : m);
    final highlight = vm.highlightedDayIndex;

    return HisaabCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Last 7 days', style: s.labelL),
                    const SizedBox(height: 2),
                    Text(
                      'Avg ${Pkr.format(vm.weekAverage)} / day',
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                  ],
                ),
              ),
              Text(Pkr.format(vm.weekTotal), style: s.titleM),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                minY: 0,
                maxY: maxAmount <= 0 ? 1000.0 : maxAmount * 1.1,
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index != highlight) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            Pkr.compact(days[index].amount),
                            style: s.overline.copyWith(
                              color: c.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= days.length) {
                          return const SizedBox.shrink();
                        }
                        final selected = index == highlight;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            days[index].dayLabel,
                            style: s.overline.copyWith(
                              color: selected ? c.primary : c.textMuted,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < days.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: days[i].amount.toDouble(),
                          width: 28,
                          color: i == highlight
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

class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.vm});

  final DashboardViewModel vm;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    final under = vm.isUnderBudget;
    final pillBackground = under ? c.primaryContainer : c.expenseBg;
    final pillForeground = under ? c.primary : c.expense;
    final difference = Pkr.format(vm.projectedDifference.abs());

    return HisaabCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Projected month-end spend',
                      style: s.caption.copyWith(color: c.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(Pkr.format(vm.projectedMonthEnd), style: s.titleL),
                  ],
                ),
              ),
              HisaabPill(
                label: under ? 'Under budget' : 'Over budget',
                background: pillBackground,
                foreground: pillForeground,
                icon: under
                    ? Icons.trending_down_rounded
                    : Icons.trending_up_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: c.chip)),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: vm.projectedRatio,
                    child: ColoredBox(color: c.primary.withValues(alpha: 0.32)),
                  ),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: vm.spentRatio,
                    child: ColoredBox(color: c.primary),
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
                  'Spent ${Pkr.format(vm.spentThisMonth)}',
                  style: s.labelM.copyWith(fontSize: 12),
                ),
              ),
              Text(
                'Budget ${Pkr.format(vm.monthlyBudget)}',
                style: s.caption.copyWith(color: c.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            under
                ? 'At your current pace you will finish about $difference under budget.'
                : 'At your current pace you will finish about $difference over budget.',
            style: s.caption.copyWith(color: c.textMuted),
          ),
        ],
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  const _AlertBanner({required this.alert});

  final UnusualSpendingAlert alert;

  @override
  Widget build(BuildContext context) {
    final c = context.hc;
    final s = context.ts;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.reviewBg,
        borderRadius: BorderRadius.circular(HisaabRadius.item),
        border: Border.all(color: c.review.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: c.review, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title, style: s.labelL),
                const SizedBox(height: 2),
                Text(
                  alert.message,
                  style: s.bodyM.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}