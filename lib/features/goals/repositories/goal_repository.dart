import '../../../services/goal_service.dart';
import '../models/goal_model.dart';

class GoalRepository {
  final GoalService _goalService;
  final String _userId;

  GoalRepository({
    required GoalService goalService,
    required String userId,
  // ignore: prefer_initializing_formals
  })  : _goalService = goalService,
        // ignore: prefer_initializing_formals
        _userId = userId;

  Stream<List<GoalModel>> getGoals() => _goalService.getGoals(_userId);

  Future<void> addGoal({
    required String title,
    required String description,
    required double targetAmount,
    required double currentAmount,
    required DateTime deadline,
  }) async {
    final now = DateTime.now();
    final goal = GoalModel(
      id: '',
      userId: _userId,
      title: title,
      description: description,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      deadline: deadline,
      createdAt: now,
      updatedAt: now,
    );
    await _goalService.addGoal(goal.toMap());
  }

  Future<void> updateGoal(GoalModel goal) async {
    await _goalService.updateGoal(
      goal.id,
      goal.copyWith(updatedAt: DateTime.now()).toMap(),
    );
  }

  Future<void> deleteGoal(String id) async {
    await _goalService.deleteGoal(id);
  }
}
