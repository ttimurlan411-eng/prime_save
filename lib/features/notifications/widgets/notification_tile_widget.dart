import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/notification_model.dart';
import '../providers/notification_providers.dart';

class NotificationTileWidget extends ConsumerWidget {
  final NotificationModel notification;

  const NotificationTileWidget({super.key, required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icon, color) = _typeInfo(notification.type);
    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.expenseRed.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) {
        final userId = ref.read(authProvider).user?.uid ?? '';
        ref.read(notificationRepositoryProvider).deleteNotification(
              userId,
              notification.id,
            );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: notification.isRead
              ? AppColors.cardBackground
              : AppColors.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: !notification.isRead
              ? Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2), width: 1)
              : null,
        ),
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          title: Text(
            notification.title,
            style: TextStyle(
              color: AppColors.onSurface,
              fontWeight:
                  notification.isRead ? FontWeight.w400 : FontWeight.w600,
              fontSize: 14,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                notification.message,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 13,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(notification.createdAt),
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          trailing: notification.isRead
              ? null
              : GestureDetector(
                  onTap: () {
                    final userId = ref.read(authProvider).user?.uid ?? '';
                    ref
                        .read(notificationRepositoryProvider)
                        .markAsRead(userId, notification.id);
                  },
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  (IconData, Color) _typeInfo(NotificationType type) {
    switch (type) {
      case NotificationType.budgetAlert:
        return (Icons.account_balance_wallet_outlined, AppColors.warning);
      case NotificationType.goalReminder:
        return (Icons.flag_outlined, AppColors.info);
      case NotificationType.goalAchievement:
        return (Icons.emoji_events_outlined, AppColors.incomeGreen);
      case NotificationType.expenseReminder:
        return (Icons.receipt_long_outlined, AppColors.tertiary);
      case NotificationType.general:
        return (Icons.notifications_outlined, AppColors.primary);
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}
