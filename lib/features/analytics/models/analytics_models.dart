enum AnalyticsFilter { weekly, monthly, yearly }

class AnalyticsData {
  final double totalExpenses;
  final double monthlySpending;
  final List<CategorySpending> categories;
  final List<MonthlyTrend> monthlyTrend;
  final BudgetAnalytics? budget;
  final GoalAnalytics goals;
  final List<FinancialInsight> insights;
  final List<CategorySpending> topCategories;
  final double savingsRate;
  final List<DailySpending> dailySpending;

  const AnalyticsData({
    this.totalExpenses = 0,
    this.monthlySpending = 0,
    this.categories = const [],
    this.monthlyTrend = const [],
    this.budget,
    this.goals = const GoalAnalytics(),
    this.insights = const [],
    this.topCategories = const [],
    this.savingsRate = 0,
    this.dailySpending = const [],
  });
}

class CategorySpending {
  final String category;
  final double amount;
  final double percentage;

  const CategorySpending({
    required this.category,
    required this.amount,
    this.percentage = 0,
  });
}

class MonthlyTrend {
  final String label;
  final double amount;

  const MonthlyTrend({
    required this.label,
    required this.amount,
  });
}

class DailySpending {
  final DateTime date;
  final double amount;

  const DailySpending({
    required this.date,
    required this.amount,
  });
}

class BudgetAnalytics {
  final double budgetAmount;
  final double spentAmount;

  const BudgetAnalytics({
    this.budgetAmount = 0,
    this.spentAmount = 0,
  });

  double get remainingAmount {
    final r = budgetAmount - spentAmount;
    return r > 0 ? r : 0;
  }

  double get usagePercentage {
    if (budgetAmount <= 0) return 0;
    return (spentAmount / budgetAmount) * 100;
  }

  bool get isOverBudget => spentAmount >= budgetAmount;
}

class GoalAnalytics {
  final int totalGoals;
  final int completedGoals;
  final int activeGoals;
  final double totalTarget;
  final double totalSaved;

  const GoalAnalytics({
    this.totalGoals = 0,
    this.completedGoals = 0,
    this.activeGoals = 0,
    this.totalTarget = 0,
    this.totalSaved = 0,
  });

  double get completionPercentage {
    if (totalTarget <= 0) return 0;
    return (totalSaved / totalTarget) * 100;
  }
}

enum InsightType { positive, warning, critical }

class FinancialInsight {
  final String message;
  final InsightType type;

  const FinancialInsight({
    required this.message,
    required this.type,
  });
}

class AnalyticsState {
  final AnalyticsData data;
  final AnalyticsFilter filter;
  final bool isLoading;
  final String? error;

  const AnalyticsState({
    this.data = const AnalyticsData(),
    this.filter = AnalyticsFilter.monthly,
    this.isLoading = false,
    this.error,
  });

  AnalyticsState copyWith({
    AnalyticsData? data,
    AnalyticsFilter? filter,
    bool? isLoading,
    String? error,
  }) {
    return AnalyticsState(
      data: data ?? this.data,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
