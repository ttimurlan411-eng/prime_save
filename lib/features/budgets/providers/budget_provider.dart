import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/budget_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/budget_model.dart';
import '../repositories/budget_repository.dart';

final budgetServiceProvider = Provider<BudgetService>((ref) {
  return BudgetService();
});

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.uid ?? '';
  final budgetService = ref.watch(budgetServiceProvider);
  return BudgetRepository(
    budgetService: budgetService,
    userId: userId,
  );
});

class BudgetState {
  final List<BudgetModel> budgets;
  final double currentMonthSpent;
  final bool isLoading;
  final String? error;

  const BudgetState({
    this.budgets = const [],
    this.currentMonthSpent = 0,
    this.isLoading = false,
    this.error,
  });

  BudgetModel? get currentBudget {
    final now = DateTime.now();
    try {
      return budgets.firstWhere(
        (b) => b.month == now.month && b.year == now.year,
      );
    } catch (_) {
      return null;
    }
  }

  List<BudgetModel> get history {
    final now = DateTime.now();
    return budgets
        .where((b) => b.year < now.year || (b.year == now.year && b.month < now.month))
        .toList();
  }

  BudgetState copyWith({
    List<BudgetModel>? budgets,
    double? currentMonthSpent,
    bool? isLoading,
    String? error,
  }) {
    return BudgetState(
      budgets: budgets ?? this.budgets,
      currentMonthSpent: currentMonthSpent ?? this.currentMonthSpent,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final budgetProvider =
    StateNotifierProvider<BudgetNotifier, BudgetState>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return BudgetNotifier(repository);
});

class BudgetNotifier extends StateNotifier<BudgetState> {
  final BudgetRepository _repository;
  StreamSubscription? _budgetSubscription;
  StreamSubscription? _expenseSubscription;

  BudgetNotifier(this._repository) : super(const BudgetState()) {
    _init();
  }

  void _init() {
    state = state.copyWith(isLoading: true);

    final now = DateTime.now();

    _budgetSubscription = _repository.getBudgets().listen(
          (budgets) => state = state.copyWith(
            budgets: budgets,
            isLoading: false,
            error: null,
          ),
          onError: (error) => state = state.copyWith(
            isLoading: false,
            error: error.toString(),
          ),
        );

    _expenseSubscription =
        _repository.getMonthlyExpenses(now.month, now.year).listen(
              (spent) => state = state.copyWith(currentMonthSpent: spent),
              onError: (error) => state = state.copyWith(
                error: error.toString(),
              ),
            );
  }

  Future<bool> addBudget({
    required double totalBudget,
    required int month,
    required int year,
  }) async {
    try {
      await _repository.addBudget(
        totalBudget: totalBudget,
        month: month,
        year: year,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> updateBudget({
    required String id,
    required double totalBudget,
  }) async {
    try {
      await _repository.updateBudget(
        id: id,
        totalBudget: totalBudget,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> deleteBudget(String id) async {
    try {
      await _repository.deleteBudget(id);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    _budgetSubscription?.cancel();
    _expenseSubscription?.cancel();
    super.dispose();
  }
}
