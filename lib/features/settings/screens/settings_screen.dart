import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../notifications/providers/notification_providers.dart';
import '../providers/settings_provider.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SettingsSection(title: 'ACCOUNT', children: [
            SettingsTile(
              leadingIcon: Icons.person_outline,
              title: 'Profile',
              subtitle: authState.user?.displayName ?? authState.user?.email,
              onTap: () => context.push('/settings/profile'),
            ),
          ]),
          SettingsSection(title: 'APPEARANCE', children: [
            SettingsTile(
              leadingIcon: Icons.dark_mode_outlined,
              title: 'Theme',
              trailing: DropdownButton<ThemeMode>(
                value: themeMode,
                dropdownColor: AppColors.cardBackground,
                underline: const SizedBox(),
                style: const TextStyle(color: AppColors.primary, fontSize: 14),
                onChanged: (mode) {
                  if (mode != null) {
                    ref.read(themeModeProvider.notifier).setThemeMode(mode);
                  }
                },
                items: const [
                  DropdownMenuItem(
                    value: ThemeMode.light,
                    child: Text('Light'),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.dark,
                    child: Text('Dark'),
                  ),
                  DropdownMenuItem(
                    value: ThemeMode.system,
                    child: Text('System'),
                  ),
                ],
              ),
            ),
          ]),
          SettingsSection(title: 'NOTIFICATIONS', children: [
            SettingsTile(
              leadingIcon: Icons.notifications_active_outlined,
              title: 'Notification Center',
              subtitle: (ref.watch(unreadCountProvider) > 0)
                  ? '${ref.watch(unreadCountProvider)} unread'
                  : 'View all notifications',
              trailing: ref.watch(unreadCountProvider) > 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.expenseRed,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${ref.watch(unreadCountProvider)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : const Icon(Icons.chevron_right,
                      color: AppColors.onSurfaceVariant),
              onTap: () => context.push('/settings/notifications'),
            ),
            SettingsTile(
              leadingIcon: Icons.tune_outlined,
              title: 'Notification Settings',
              subtitle: 'Budget, goal, and expense alerts',
              onTap: () => context.push('/settings/notifications/prefs'),
            ),
            _GeneralNotificationToggle(),
          ]),
          SettingsSection(title: 'SECURITY', children: [
            SettingsTile(
              leadingIcon: Icons.lock_outline,
              title: 'Change Password',
              subtitle: 'Update your account password',
              onTap: () => context.push('/forgot-password'),
            ),
          ]),
          SettingsSection(title: 'SUPPORT', children: [
            SettingsTile(
              leadingIcon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'FAQ, contact us',
              onTap: () => context.push('/settings/support'),
            ),
          ]),
          SettingsSection(title: 'DATA', children: [
            SettingsTile(
              leadingIcon: Icons.bar_chart_outlined,
              title: 'Reports & Export',
              subtitle: 'PDF, CSV, Excel reports',
              onTap: () => context.push('/settings/reports'),
            ),
          ]),
          SettingsSection(title: 'ABOUT', children: [
            SettingsTile(
              leadingIcon: Icons.info_outline,
              title: 'About Prime Save',
              subtitle: 'Version 1.0.0',
              onTap: () => context.push('/settings/about'),
            ),
          ]),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () => _showLogoutDialog(context, ref),
              icon: const Icon(Icons.logout, color: AppColors.expenseRed),
              label: const Text(
                'Sign Out',
                style: TextStyle(color: AppColors.expenseRed),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.expenseRed),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text(
          'Sign Out',
          style: TextStyle(color: AppColors.onSurface),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: AppColors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(authProvider.notifier).signOut();
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.expenseRed),
            ),
          ),
        ],
      ),
    );
  }
}

class _GeneralNotificationToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(notificationsEnabledProvider);
    return SettingsTile(
      leadingIcon: Icons.notifications_outlined,
      title: 'Push Notifications',
      trailing: Switch(
        value: enabled,
        activeThumbColor: AppColors.primary,
        onChanged: (v) =>
            ref.read(notificationsEnabledProvider.notifier).setEnabled(v),
      ),
      onTap: () => ref
          .read(notificationsEnabledProvider.notifier)
          .setEnabled(!enabled),
    );
  }
}
