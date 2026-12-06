import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';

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

  double get spentRatio => (spentThisMonth / monthlyBudget).clamp(0.0, 1.0);

  double get projectedRatio =>
      (projectedMonthEnd / monthlyBudget).clamp(0.0, 1.0);

  /// Realistic Pakistani sample data (Rs.) for the design review build.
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

/// HOOK: Connect to Riverpod provider.
/// Replace the body with a provider that reads the SQLite repository and
/// computes the month, category and 7-day aggregates.
final dashboardViewModelProvider = Provider<DashboardViewModel>((ref) {
  return DashboardViewModel.sample();
});