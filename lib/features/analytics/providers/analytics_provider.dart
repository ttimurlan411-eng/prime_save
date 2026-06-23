import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/analytics_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/analytics_models.dart';
import '../repositories/analytics_repository.dart';

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.uid ?? '';
  final service = ref.watch(analyticsServiceProvider);
  return AnalyticsRepository(analyticsService: service, userId: userId);
});

final analyticsFilterProvider = StateProvider<AnalyticsFilter>((ref) {
  return AnalyticsFilter.monthly;
});

final analyticsProvider =
    StateNotifierProvider<AnalyticsNotifier, AnalyticsState>((ref) {
  final repository = ref.watch(analyticsRepositoryProvider);
  return AnalyticsNotifier(repository, ref);
});

class AnalyticsNotifier extends StateNotifier<AnalyticsState> {
  final AnalyticsRepository _repository;
  final Ref _ref;
  StreamSubscription? _expenseSub;
  StreamSubscription? _goalSub;
  StreamSubscription? _budgetSub;

  AnalyticsNotifier(this._repository, this._ref)
      : super(const AnalyticsState(isLoading: true)) {
    _init();
  }

  void _init() {
    _expenseSub = _repository.getExpenses().listen(
          (_) => _computeAnalytics(),
          onError: (e) => state = state.copyWith(
            error: e.toString(),
            isLoading: false,
          ),
        );

    _goalSub = _repository.getGoals().listen(
          (_) => _computeAnalytics(),
          onError: (e) => state = state.copyWith(error: e.toString()),
        );

    _budgetSub = _repository.getBudgets().listen(
          (_) => _computeAnalytics(),
          onError: (e) => state = state.copyWith(error: e.toString()),
        );
  }

  void _computeAnalytics() async {
    try {
      final expensesSnap = await _repository.getExpenses().first;
      final goalsSnap = await _repository.getGoals().first;
      final budgetsSnap = await _repository.getBudgets().first;

      final parsedExpenses = _parseExpenses(expensesSnap);
      final parsedGoals = _parseGoals(goalsSnap);
      final parsedBudgets = _parseBudgets(budgetsSnap);

      final data = _buildAnalytics(
        parsedExpenses,
        parsedGoals,
        parsedBudgets,
      );

      state = state.copyWith(data: data, isLoading: false, error: null);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  List<_ExpenseEntry> _parseExpenses(QuerySnapshot snap) {
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return _ExpenseEntry(
        amount: (data['amount'] as num).toDouble(),
        category: data['category'] as String? ?? 'Other',
        date: (data['date'] as Timestamp).toDate(),
      );
    }).toList();
  }

  List<_GoalEntry> _parseGoals(QuerySnapshot snap) {
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return _GoalEntry(
        targetAmount: (data['targetAmount'] as num).toDouble(),
        currentAmount: (data['currentAmount'] as num).toDouble(),
      );
    }).toList();
  }

  List<_BudgetEntry> _parseBudgets(QuerySnapshot snap) {
    return snap.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return _BudgetEntry(
        totalBudget: (data['totalBudget'] as num).toDouble(),
        month: data['month'] as int,
        year: data['year'] as int,
      );
    }).toList();
  }

  AnalyticsData _buildAnalytics(
    List<_ExpenseEntry> expenses,
    List<_GoalEntry> goals,
    List<_BudgetEntry> budgets,
  ) {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;

    final totalExpenses =
        expenses.fold<double>(0, (t, e) => t + e.amount);

    final monthlyExpenses = expenses
        .where(
            (e) => e.date.month == currentMonth && e.date.year == currentYear)
        .toList();
    final monthlySpending =
        monthlyExpenses.fold<double>(0, (t, e) => t + e.amount);

    final categories = _computeCategories(expenses);
    final topCategories = _computeTopCategories(categories);
    final monthlyTrend = _computeMonthlyTrend(expenses);
    final dailySpending =
        _computeDailySpending(expenses, currentMonth, currentYear);

    final budget = _computeBudgetAnalytics(budgets, monthlySpending);
    final goalAnalytics = _computeGoalAnalytics(goals);

    final savingsRate = _computeSavingsRate(budget, monthlySpending);
    final insights = _generateInsights(
      categories,
      budget,
      goalAnalytics,
      monthlySpending,
    );

    return AnalyticsData(
      totalExpenses: totalExpenses,
      monthlySpending: monthlySpending,
      categories: categories,
      monthlyTrend: monthlyTrend,
      dailySpending: dailySpending,
      budget: budget,
      goals: goalAnalytics,
      insights: insights,
      topCategories: topCategories,
      savingsRate: savingsRate,
    );
  }

  List<CategorySpending> _computeCategories(List<_ExpenseEntry> expenses) {
    final map = <String, double>{};
    for (final e in expenses) {
      map.update(e.category, (v) => v + e.amount, ifAbsent: () => e.amount);
    }
    final total = map.values.fold<double>(0, (a, b) => a + b);
    return map.entries.map((e) {
      return CategorySpending(
        category: e.key,
        amount: e.value,
        percentage: total > 0 ? (e.value / total) * 100 : 0,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }

  List<CategorySpending> _computeTopCategories(List<CategorySpending> cats) {
    if (cats.length <= 5) return cats;
    return cats.sublist(0, 5);
  }

  List<MonthlyTrend> _computeMonthlyTrend(List<_ExpenseEntry> expenses) {
    final map = <String, double>{};
    for (final e in expenses) {
      final key =
          '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}';
      map.update(key, (v) => v + e.amount, ifAbsent: () => e.amount);
    }
    final entries = map.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return entries.map((e) {
      final parts = e.key.split('-');
      final month = int.parse(parts[1]);
      return MonthlyTrend(label: months[month - 1], amount: e.value);
    }).toList();
  }

  List<DailySpending> _computeDailySpending(
    List<_ExpenseEntry> expenses,
    int month,
    int year,
  ) {
    final map = <int, double>{};
    for (final e in expenses) {
      if (e.date.month == month && e.date.year == year) {
        map.update(e.date.day, (v) => v + e.amount, ifAbsent: () => e.amount);
      }
    }
    return map.entries
        .map((e) => DailySpending(date: DateTime(year, month, e.key), amount: e.value))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  BudgetAnalytics? _computeBudgetAnalytics(
    List<_BudgetEntry> budgets,
    double monthlySpending,
  ) {
    final now = DateTime.now();
    final currentBudget =
        budgets.where((b) => b.month == now.month && b.year == now.year);
    final budget = currentBudget.isNotEmpty ? currentBudget.first : null;
    if (budget == null) return null;
    return BudgetAnalytics(
      budgetAmount: budget.totalBudget,
      spentAmount: monthlySpending,
    );
  }

  GoalAnalytics _computeGoalAnalytics(List<_GoalEntry> goals) {
    final total = goals.length;
    final completed =
        goals.where((g) => g.currentAmount >= g.targetAmount).length;
    final active = total - completed;
    final totalTarget =
        goals.fold<double>(0, (t, g) => t + g.targetAmount);
    final totalSaved =
        goals.fold<double>(0, (t, g) => t + g.currentAmount);

    return GoalAnalytics(
      totalGoals: total,
      completedGoals: completed,
      activeGoals: active,
      totalTarget: totalTarget,
      totalSaved: totalSaved,
    );
  }

  double _computeSavingsRate(
    BudgetAnalytics? budget,
    double monthlySpending,
  ) {
    final income = budget?.budgetAmount ?? 0;
    if (income <= 0) return 0;
    return ((income - monthlySpending) / income) * 100;
  }

  List<FinancialInsight> _generateInsights(
    List<CategorySpending> categories,
    BudgetAnalytics? budget,
    GoalAnalytics goals,
    double monthlySpending,
  ) {
    final insights = <FinancialInsight>[];

    if (budget != null) {
      if (budget.usagePercentage >= 100) {
        insights.add(const FinancialInsight(
          message: 'You have exceeded your monthly budget',
          type: InsightType.critical,
        ));
      } else if (budget.usagePercentage >= 80) {
        insights.add(FinancialInsight(
          message:
              'You\'ve used ${budget.usagePercentage.toStringAsFixed(0)}% of your monthly budget',
          type: InsightType.warning,
        ));
      } else {
        insights.add(const FinancialInsight(
          message: 'Your spending is within budget this month',
          type: InsightType.positive,
        ));
      }
    }

    if (goals.totalGoals > 0) {
      insights.add(FinancialInsight(
        message: goals.completedGoals > 0
            ? 'You\'ve completed ${goals.completedGoals} of ${goals.totalGoals} savings goals'
            : 'Your savings goal is ${goals.completionPercentage.toStringAsFixed(0)}% completed',
        type: goals.completionPercentage >= 50
            ? InsightType.positive
            : InsightType.warning,
      ));
    }

    if (categories.isNotEmpty) {
      final top = categories.first;
      insights.add(FinancialInsight(
        message:
            '${top.category} is your largest spending category at ${top.percentage.toStringAsFixed(1)}%',
        type: InsightType.warning,
      ));
    }

    if (monthlySpending > 0) {
      insights.add(FinancialInsight(
        message:
            'Monthly spending: ${monthlySpending.toStringAsFixed(0)} currency units',
        type: InsightType.positive,
      ));
    }

    if (insights.isEmpty) {
      insights.add(const FinancialInsight(
        message: 'Start tracking expenses to see insights',
        type: InsightType.positive,
      ));
    }

    return insights;
  }

  void setFilter(AnalyticsFilter filter) {
    _ref.read(analyticsFilterProvider.notifier).state = filter;
    _computeAnalytics();
  }

  @override
  void dispose() {
    _expenseSub?.cancel();
    _goalSub?.cancel();
    _budgetSub?.cancel();
    super.dispose();
  }
}

class _ExpenseEntry {
  final double amount;
  final String category;
  final DateTime date;
  const _ExpenseEntry({
    required this.amount,
    required this.category,
    required this.date,
  });
}

class _GoalEntry {
  final double targetAmount;
  final double currentAmount;
  const _GoalEntry({
    required this.targetAmount,
    required this.currentAmount,
  });
}

class _BudgetEntry {
  final double totalBudget;
  final int month;
  final int year;
  const _BudgetEntry({
    required this.totalBudget,
    required this.month,
    required this.year,
  });
}
