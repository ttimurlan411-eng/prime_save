import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/local_notification_service.dart';
import '../../budgets/models/budget_model.dart';
import '../../goals/models/goal_model.dart';
import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';

const _sentAlertsKey = 'sent_alert_keys';

class ReminderService {
  final NotificationRepository _repo;
  final LocalNotificationService _localNotif;

  ReminderService({
    required NotificationRepository repo,
    required LocalNotificationService localNotif,
  })  : _repo = repo,
        _localNotif = localNotif;

  Future<void> checkBudgets({
    required String userId,
    required List<BudgetModel> budgets,
    required NotificationPreferences prefs,
  }) async {
    if (!prefs.budgetAlerts) return;

    final sentKeys = await _getSentKeys();

    for (final budget in budgets) {
      final usage = budget.usagePercentage;

      if (usage >= 100 && !sentKeys.contains('budget_100_${budget.id}')) {
    await _createNotification(
      userId: userId,
      key: 'budget_100_${budget.id}',
      type: NotificationType.budgetAlert,
      title: 'Budget Exceeded \u{26A0}\u{FE0F}',
          message:
              'Your ${budget.monthLabel} budget has been exceeded by \$${budget.overBudgetAmount.toStringAsFixed(2)}.',
        );
      } else if (usage >= 80 && usage < 100 &&
          !sentKeys.contains('budget_80_${budget.id}')) {
        await _createNotification(
          userId: userId,
          key: 'budget_80_${budget.id}',
          type: NotificationType.budgetAlert,
          title: 'Budget Warning',
          message:
              'You have used ${usage.toStringAsFixed(0)}% of your ${budget.monthLabel} budget.',
        );
      } else if (usage >= 50 && usage < 80 &&
          !sentKeys.contains('budget_50_${budget.id}')) {
        await _createNotification(
          userId: userId,
          key: 'budget_50_${budget.id}',
          type: NotificationType.budgetAlert,
          title: 'Budget Alert',
          message:
              'You have used ${usage.toStringAsFixed(0)}% of your ${budget.monthLabel} budget.',
        );
      }
    }
  }

  Future<void> checkGoals({
    required String userId,
    required List<GoalModel> goals,
    required NotificationPreferences prefs,
  }) async {
    if (!prefs.goalReminders) return;

    final sentKeys = await _getSentKeys();

    for (final goal in goals) {
      if (goal.isCompleted &&
          !sentKeys.contains('goal_done_${goal.id}')) {
        await _createNotification(
          userId: userId,
          key: 'goal_done_${goal.id}',
          type: NotificationType.goalAchievement,
          title: 'Goal Completed! \u{1F389}',
          message:
              'Congratulations! Your savings goal "${goal.title}" has been completed.',
        );
        continue;
      }

      if (goal.isCompleted) continue;

      final daysLeft = goal.daysRemaining;

      if (daysLeft == 1 && !sentKeys.contains('goal_1_${goal.id}')) {
        await _createNotification(
          userId: userId,
          key: 'goal_1_${goal.id}',
          type: NotificationType.goalReminder,
          title: 'Goal Deadline Tomorrow',
          message:
              'Your "${goal.title}" goal deadline is tomorrow. Only \$${goal.remainingAmount.toStringAsFixed(2)} remaining.',
        );
      } else if (daysLeft == 7 && !sentKeys.contains('goal_7_${goal.id}')) {
        await _createNotification(
          userId: userId,
          key: 'goal_7_${goal.id}',
          type: NotificationType.goalReminder,
          title: 'Goal Deadline Approaching',
          message:
              'Your "${goal.title}" goal deadline is in 7 days. Keep saving!',
        );
      } else if (daysLeft == 14 && !sentKeys.contains('goal_14_${goal.id}')) {
        await _createNotification(
          userId: userId,
          key: 'goal_14_${goal.id}',
          type: NotificationType.goalReminder,
          title: 'Goal Deadline Approaching',
          message:
              'Your "${goal.title}" goal deadline is in 14 days. Stay on track!',
        );
      } else if (daysLeft == 30 && !sentKeys.contains('goal_30_${goal.id}')) {
        await _createNotification(
          userId: userId,
          key: 'goal_30_${goal.id}',
          type: NotificationType.goalReminder,
          title: 'Goal Deadline Approaching',
          message:
              'Your "${goal.title}" goal deadline is in 30 days. You can do it!',
        );
      }
    }
  }

  Future<void> _createNotification({
    required String userId,
    required String key,
    required NotificationType type,
    required String title,
    required String message,
  }) async {
    final now = DateTime.now();
    final notification = NotificationModel(
      id: '${now.millisecondsSinceEpoch}_${key.hashCode}',
      userId: userId,
      title: title,
      message: message,
      type: type,
      createdAt: DateTime.now(),
    );

    await _repo.addNotification(notification);

    await _localNotif.initialize();
    await _localNotif.showNotification(
      id: notification.id.hashCode,
      title: title,
      body: message,
    );

    await _saveSentKey(key);
  }

  Future<Set<String>> _getSentKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sentAlertsKey);
    if (raw == null) return {};
    try {
      return Set<String>.from(jsonDecode(raw) as List);
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveSentKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sentAlertsKey);
    final keys = raw != null
        ? Set<String>.from(jsonDecode(raw) as List)
        : <String>{};
    keys.add(key);
    await prefs.setString(_sentAlertsKey, jsonEncode(keys.toList()));
  }
}
