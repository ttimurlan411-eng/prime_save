import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  budgetAlert,
  goalReminder,
  goalAchievement,
  expenseReminder,
  general;

  String get label {
    switch (this) {
      case NotificationType.budgetAlert:
        return 'budget_alert';
      case NotificationType.goalReminder:
        return 'goal_reminder';
      case NotificationType.goalAchievement:
        return 'goal_achievement';
      case NotificationType.expenseReminder:
        return 'expense_reminder';
      case NotificationType.general:
        return 'general';
    }
  }

  static NotificationType fromString(String value) {
    switch (value) {
      case 'budget_alert':
        return NotificationType.budgetAlert;
      case 'goal_reminder':
        return NotificationType.goalReminder;
      case 'goal_achievement':
        return NotificationType.goalAchievement;
      case 'expense_reminder':
        return NotificationType.expenseReminder;
      default:
        return NotificationType.general;
    }
  }
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'title': title,
        'message': message,
        'type': type.label,
        'isRead': isRead,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) =>
      NotificationModel(
        id: id,
        userId: map['userId'] as String? ?? '',
        title: map['title'] as String? ?? '',
        message: map['message'] as String? ?? '',
        type: NotificationType.fromString(map['type'] as String? ?? 'general'),
        isRead: map['isRead'] as bool? ?? false,
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
  }) =>
      NotificationModel(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        message: message ?? this.message,
        type: type ?? this.type,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
      );
}

class NotificationPreferences {
  final bool budgetAlerts;
  final bool goalReminders;
  final bool expenseReminders;
  final bool general;

  const NotificationPreferences({
    this.budgetAlerts = true,
    this.goalReminders = true,
    this.expenseReminders = false,
    this.general = true,
  });

  Map<String, dynamic> toMap() => {
        'budgetAlerts': budgetAlerts,
        'goalReminders': goalReminders,
        'expenseReminders': expenseReminders,
        'general': general,
      };

  factory NotificationPreferences.fromMap(Map<String, dynamic> map) =>
      NotificationPreferences(
        budgetAlerts: map['budgetAlerts'] as bool? ?? true,
        goalReminders: map['goalReminders'] as bool? ?? true,
        expenseReminders: map['expenseReminders'] as bool? ?? false,
        general: map['general'] as bool? ?? true,
      );

  NotificationPreferences copyWith({
    bool? budgetAlerts,
    bool? goalReminders,
    bool? expenseReminders,
    bool? general,
  }) =>
      NotificationPreferences(
        budgetAlerts: budgetAlerts ?? this.budgetAlerts,
        goalReminders: goalReminders ?? this.goalReminders,
        expenseReminders: expenseReminders ?? this.expenseReminders,
        general: general ?? this.general,
      );
}
