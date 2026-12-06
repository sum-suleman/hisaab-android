import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/app_settings.dart';
import '../common/hisaab_widgets.dart';
import '../settings/settings_screen.dart';
import '../transactions/transactions_view_model.dart';

/// One slice of the category donut chart.
@immutable
class CategorySpend {
  const CategorySpend({
    required this.name,
    required this.amount,
    required this.color,
  });

  final String name;
  final int amount;
  final Color color;
}

/// One bar of the 7-day spending chart.
@immutable
class DailySpend {
  const DailySpend({required this.dayLabel, required this.amount});

  final String dayLabel;
  final int amount;
}

/// Unusual-spending banner content.
@immutable
class UnusualSpendingAlert {
  const UnusualSpendingAlert({required this.title, required this.message});

  final String title;
  final String message;
}

/// Everything the Dashboard screen needs, decoupled from SQLite / backend.
@immutable
class DashboardViewModel {
  const DashboardViewModel({
    required this.monthlyBudget,
    required this.spentThisMonth,
    required this.fixedBills,
    required this.daysLeft,
    required this.projectedMonthEnd,
    required this.categories,
    required this.lastSevenDays,
    required this.highlightedDayIndex,
    this.alert,
  });

  final int monthlyBudget;
  final int spentThisMonth;
  final int fixedBills;
  final int daysLeft;
  final int projectedMonthEnd;
  final List<CategorySpend> categories;
  final List<DailySpend> lastSevenDays;
  final int highlightedDayIndex;
  final UnusualSpendingAlert? alert;

  /// (Monthly Budget − Spent − Fixed Bills) ÷ days left.
  int get safeToSpendPerDay =>
      ((monthlyBudget - spentThisMonth - fixedBills) / daysLeft).floor();

  int get weekTotal =>
      lastSevenDays.fold<int>(0, (sum, day) => sum + day.amount);

  int get weekAverage => (weekTotal / lastSevenDays.length).round();

  int get projectedDifference => monthlyBudget - projectedMonthEnd;

  bool get isUnderBudget => projectedDifference >= 0;

  double get spentRatio =>
      monthlyBudget <= 0 ? 0.0 : (spentThisMonth / monthlyBudget).clamp(0.0, 1.0);

  double get projectedRatio => monthlyBudget <= 0
      ? 0.0
      : (projectedMonthEnd / monthlyBudget).clamp(0.0, 1.0);

  /// Realistic Pakistani sample data (Rs.) for previews & tests.
  factory DashboardViewModel.sample() {
    return const DashboardViewModel(
      monthlyBudget: 80000,
      spentThisMonth: 42100,
      fixedBills: 12000,
      daysLeft: 14,
      projectedMonthEnd: 78900,
      highlightedDayIndex: 6,
      categories: <CategorySpend>[
        CategorySpend(name: 'Food', amount: 12400, color: HisaabChartColors.food),
        CategorySpend(
          name: 'Transport',
          amount: 6800,
          color: HisaabChartColors.transport,
        ),
        CategorySpend(name: 'Bills', amount: 9500, color: HisaabChartColors.bills),
        CategorySpend(
          name: 'Shopping',
          amount: 7200,
          color: HisaabChartColors.shopping,
        ),
        CategorySpend(
          name: 'Health',
          amount: 3400,
          color: HisaabChartColors.health,
        ),
        CategorySpend(
          name: 'Education',
          amount: 2800,
          color: HisaabChartColors.education,
        ),
      ],
      lastSevenDays: <DailySpend>[
        DailySpend(dayLabel: 'Sun', amount: 1950),
        DailySpend(dayLabel: 'Mon', amount: 2350),
        DailySpend(dayLabel: 'Tue', amount: 1250),
        DailySpend(dayLabel: 'Wed', amount: 3100),
        DailySpend(dayLabel: 'Thu', amount: 2300),
        DailySpend(dayLabel: 'Fri', amount: 1670),
        DailySpend(dayLabel: 'Sat', amount: 3700),
      ],
      alert: UnusualSpendingAlert(
        title: 'Unusual spending detected',
        message: 'Shopping is 2.4× higher than your usual week: Rs. 7,200 so far.',
      ),
    );
  }
}

Color _categoryChartColor(TxCategory category) => switch (category) {
      TxCategory.food => HisaabChartColors.food,
      TxCategory.transport => HisaabChartColors.transport,
      TxCategory.bills => HisaabChartColors.bills,
      TxCategory.shopping => HisaabChartColors.shopping,
      TxCategory.health => HisaabChartColors.health,
      TxCategory.education => HisaabChartColors.education,
      TxCategory.income => HisaabChartColors.food,
    };

/// Reactive Dashboard ViewModel computed directly from Drift SQLite streams.
final dashboardViewModelProvider = Provider<DashboardViewModel>((ref) {
  final transactions = ref.watch(transactionsProvider);
  final settings =
      ref.watch(appSettingsStreamProvider).asData?.value ?? const AppSettings();

  final now = DateTime.now();
  final totalDaysInMonth = DateTime(now.year, now.month + 1, 0).day;
  final elapsedDays = now.day.clamp(1, totalDaysInMonth);
  final daysLeft = (totalDaysInMonth - now.day).clamp(1, totalDaysInMonth);

  final categoryTotals = <TxCategory, int>{
    for (final cat in kExpenseCategories) cat: 0,
  };

  var spentThisMonth = 0;
  for (final tx in transactions) {
    if (tx.amount < 0 &&
        tx.dateTime.year == now.year &&
        tx.dateTime.month == now.month) {
      final absAmount = tx.amount.abs();
      spentThisMonth += absAmount;
      if (categoryTotals.containsKey(tx.category)) {
        categoryTotals[tx.category] =
            (categoryTotals[tx.category] ?? 0) + absAmount;
      }
    }
  }

  final dailyBurnRate = spentThisMonth / elapsedDays;
  final projectedMonthEnd =
      spentThisMonth + (dailyBurnRate * (totalDaysInMonth - now.day)).round();

  final categories = <CategorySpend>[
    for (final cat in kExpenseCategories)
      CategorySpend(
        name: cat.label,
        amount: categoryTotals[cat] ?? 0,
        color: _categoryChartColor(cat),
      ),
  ];

  final todayMidnight = DateTime(now.year, now.month, now.day);
  final lastSevenDays = <DailySpend>[];
  for (var offset = 6; offset >= 0; offset--) {
    final day = todayMidnight.subtract(Duration(days: offset));
    final dayTotal = transactions
        .where(
          (t) =>
              t.amount < 0 &&
              t.dateTime.year == day.year &&
              t.dateTime.month == day.month &&
              t.dateTime.day == day.day,
        )
        .fold<int>(0, (sum, t) => sum + t.amount.abs());
    lastSevenDays.add(
      DailySpend(
        dayLabel: DateFormat('EEE').format(day),
        amount: dayTotal,
      ),
    );
  }

  UnusualSpendingAlert? alert;
  if (spentThisMonth > 0) {
    final topEntry = categoryTotals.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );
    if (topEntry.value > 0 && topEntry.value / spentThisMonth >= 0.35) {
      alert = UnusualSpendingAlert(
        title: 'Unusual spending detected',
        message:
            '${topEntry.key.label} makes up ${(topEntry.value * 100 / spentThisMonth).round()}% of your monthly spend (${Pkr.format(topEntry.value)} so far).',
      );
    }
  }

  return DashboardViewModel(
    monthlyBudget: settings.monthlyBudget,
    spentThisMonth: spentThisMonth,
    fixedBills: settings.fixedBills,
    daysLeft: daysLeft,
    projectedMonthEnd: projectedMonthEnd,
    categories: categories,
    lastSevenDays: lastSevenDays,
    highlightedDayIndex: 6,
    alert: alert,
  );
});
