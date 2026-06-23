import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/goal_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/goal_model.dart';
import '../repositories/goal_repository.dart';

final goalServiceProvider = Provider<GoalService>((ref) {
  return GoalService();
});

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  final authState = ref.watch(authProvider);
  final userId = authState.user?.uid ?? '';
  final goalService = ref.watch(goalServiceProvider);
  return GoalRepository(goalService: goalService, userId: userId);
});

class GoalsState {
  final List<GoalModel> goals;
  final bool isLoading;
  final String? error;

  const GoalsState({
    this.goals = const [],
    this.isLoading = false,
    this.error,
  });

  GoalsState copyWith({
    List<GoalModel>? goals,
    bool? isLoading,
    String? error,
  }) {
    return GoalsState(
      goals: goals ?? this.goals,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final goalsProvider = StateNotifierProvider<GoalsNotifier, GoalsState>((ref) {
  final repository = ref.watch(goalRepositoryProvider);
  return GoalsNotifier(repository);
});

class GoalsNotifier extends StateNotifier<GoalsState> {
  final GoalRepository _repository;
  StreamSubscription? _subscription;

  GoalsNotifier(this._repository) : super(const GoalsState()) {
    _init();
  }

  void _init() {
    state = state.copyWith(isLoading: true);
    _subscription = _repository.getGoals().listen(
          (goals) => state = state.copyWith(
            goals: goals,
            isLoading: false,
            error: null,
          ),
          onError: (error) => state = state.copyWith(
            isLoading: false,
            error: error.toString(),
          ),
        );
  }

  Future<bool> addGoal({
    required String title,
    required String description,
    required double targetAmount,
    required double currentAmount,
    required DateTime deadline,
  }) async {
    try {
      await _repository.addGoal(
        title: title,
        description: description,
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        deadline: deadline,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> updateGoal(GoalModel goal) async {
    try {
      await _repository.updateGoal(goal);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> deleteGoal(String id) async {
    try {
      await _repository.deleteGoal(id);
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
    _subscription?.cancel();
    super.dispose();
  }
}
