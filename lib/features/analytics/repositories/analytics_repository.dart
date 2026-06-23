import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../services/analytics_service.dart';

class AnalyticsRepository {
  final AnalyticsService _analyticsService;
  final String _userId;

  AnalyticsRepository({
    required AnalyticsService analyticsService,
    required String userId,
  })  : _analyticsService = analyticsService,
        _userId = userId;

  Stream<QuerySnapshot> getExpenses() {
    return _analyticsService.getExpensesSnapshot(_userId);
  }

  Stream<QuerySnapshot> getGoals() {
    return _analyticsService.getGoalsSnapshot(_userId);
  }

  Stream<QuerySnapshot> getBudgets() {
    return _analyticsService.getBudgetsSnapshot(_userId);
  }
}
