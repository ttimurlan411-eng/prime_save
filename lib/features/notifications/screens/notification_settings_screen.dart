import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../settings/widgets/settings_section.dart';
import '../../settings/widgets/settings_tile.dart';
import '../providers/notification_providers.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPreferencesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: ListView(
        children: [
          SettingsSection(title: 'ALERTS', children: [
            _PrefTile(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Budget Alerts',
              subtitle: '50%, 80%, and 100% usage alerts',
              value: prefs.budgetAlerts,
              onChanged: (v) => ref
                  .read(notificationPreferencesProvider.notifier)
                  .update(budgetAlerts: v),
            ),
            _PrefTile(
              icon: Icons.flag_outlined,
              title: 'Goal Reminders',
              subtitle: 'Deadline reminders and achievement alerts',
              value: prefs.goalReminders,
              onChanged: (v) => ref
                  .read(notificationPreferencesProvider.notifier)
                  .update(goalReminders: v),
            ),
            _PrefTile(
              icon: Icons.receipt_long_outlined,
              title: 'Expense Reminders',
              subtitle: 'Daily and weekly tracking reminders',
              value: prefs.expenseReminders,
              onChanged: (v) => ref
                  .read(notificationPreferencesProvider.notifier)
                  .update(expenseReminders: v),
            ),
            _PrefTile(
              icon: Icons.notifications_outlined,
              title: 'General Notifications',
              subtitle: 'Other app notifications',
              value: prefs.general,
              onChanged: (v) => ref
                  .read(notificationPreferencesProvider.notifier)
                  .update(general: v),
            ),
          ]),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Notification preferences are saved locally and synced to your account.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _PrefTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrefTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      leadingIcon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Switch(
        value: value,
        activeThumbColor: AppColors.primary,
        onChanged: onChanged,
      ),
      onTap: () => onChanged(!value),
    );
  }
}
