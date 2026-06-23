import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../services/budget_service.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final BudgetService _budgetService;
  final String _userId;

  BudgetRepository({
    required BudgetService budgetService,
    required String userId,
  })  : _budgetService = budgetService,
        _userId = userId;

  Stream<List<BudgetModel>> getBudgets() {
    return _budgetService.getBudgetsSnapshot(_userId).map((snapshot) {
      return snapshot.docs.map((doc) {
        return BudgetModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  Stream<double> getMonthlyExpenses(int month, int year) {
    return _budgetService.getAllExpenses(_userId).map((snapshot) {
      double total = 0;
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final date = (data['date'] as Timestamp).toDate();
        if (date.month == month && date.year == year) {
          total += (data['amount'] as num).toDouble();
        }
      }
      return total;
    });
  }

  Stream<Map<String, double>> getAllMonthsExpenses() {
    return _budgetService.getAllExpenses(_userId).map((snapshot) {
      final map = <String, double>{};
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final date = (data['date'] as Timestamp).toDate();
        final key = '${date.year}-${date.month}';
        map.update(
          key,
          (v) => v + (data['amount'] as num).toDouble(),
          ifAbsent: () => (data['amount'] as num).toDouble(),
        );
      }
      return map;
    });
  }

  Future<void> addBudget({
    required double totalBudget,
    required int month,
    required int year,
  }) async {
    final now = DateTime.now();
    final data = {
      'userId': _userId,
      'month': month,
      'year': year,
      'totalBudget': totalBudget,
      'spentAmount': 0,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    };
    await _budgetService.addBudget(data);
  }

  Future<void> updateBudget({
    required String id,
    required double totalBudget,
  }) async {
    final data = {
      'totalBudget': totalBudget,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    };
    await _budgetService.updateBudget(id, data);
  }

  Future<void> deleteBudget(String id) async {
    await _budgetService.deleteBudget(id);
  }

  Future<bool> hasBudgetForMonth(int month, int year) async {
    final snapshot = await _budgetService
        .getBudgetsSnapshot(_userId)
        .first;
    return snapshot.docs.any((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['month'] == month && data['year'] == year;
    });
  }
}
