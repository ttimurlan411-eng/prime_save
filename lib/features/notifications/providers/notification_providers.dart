import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/providers/auth_provider.dart';
import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) {
  return NotificationRepository();
});

final notificationPreferencesProvider =
    StateNotifierProvider<NotificationPreferencesNotifier,
        NotificationPreferences>((ref) {
  return NotificationPreferencesNotifier();
});

class NotificationPreferencesNotifier
    extends StateNotifier<NotificationPreferences> {
  NotificationPreferencesNotifier() : super(const NotificationPreferences()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = NotificationPreferences(
      budgetAlerts: prefs.getBool('pref_budget_alerts') ?? true,
      goalReminders: prefs.getBool('pref_goal_reminders') ?? true,
      expenseReminders: prefs.getBool('pref_expense_reminders') ?? false,
      general: prefs.getBool('pref_general') ?? true,
    );
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pref_budget_alerts', state.budgetAlerts);
    await prefs.setBool('pref_goal_reminders', state.goalReminders);
    await prefs.setBool('pref_expense_reminders', state.expenseReminders);
    await prefs.setBool('pref_general', state.general);
  }

  Future<void> update({
    bool? budgetAlerts,
    bool? goalReminders,
    bool? expenseReminders,
    bool? general,
  }) async {
    state = state.copyWith(
      budgetAlerts: budgetAlerts,
      goalReminders: goalReminders,
      expenseReminders: expenseReminders,
      general: general,
    );
    await _save();
  }
}

final notificationsStreamProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final userId = ref.watch(authProvider).user?.uid ?? '';
  if (userId.isEmpty) return Stream.value([]);
  final repo = ref.watch(notificationRepositoryProvider);
  return repo.watchNotifications(userId);
});

final unreadCountProvider = Provider.autoDispose<int>((ref) {
  final notifications =
      ref.watch(notificationsStreamProvider).valueOrNull ?? [];
  return notifications.where((n) => !n.isRead).length;
});
