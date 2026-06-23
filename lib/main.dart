import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/budgets/providers/budget_provider.dart';
import 'features/goals/providers/goal_provider.dart';
import 'features/notifications/providers/notification_providers.dart';
import 'features/notifications/services/reminder_service.dart';
import 'features/settings/providers/settings_provider.dart';
import 'firebase_options.dart';
import 'services/fcm_service.dart';
import 'services/local_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true);
  runApp(const ProviderScope(child: PrimeSaveApp()));
}

class PrimeSaveApp extends ConsumerWidget {
  const PrimeSaveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    ref.listen(authProvider, (prev, next) {
      if (next.user != null &&
          (prev == null || prev.user?.uid != next.user?.uid)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _onAuthChanged(ref, next.user!.uid);
        });
      }
    });

    return MaterialApp.router(
      title: 'Prime Save',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

Future<void> _onAuthChanged(WidgetRef ref, String userId) async {
  try {
    final fcm = FCMService();
    await fcm.initialize(userId);

    final localNotif = LocalNotificationService();
    await localNotif.initialize();

    final repo = ref.read(notificationRepositoryProvider);
    final prefs = ref.read(notificationPreferencesProvider);

    final reminderService = ReminderService(
      repo: repo,
      localNotif: localNotif,
    );

    final budgets = ref.read(budgetProvider);
    await reminderService.checkBudgets(
      userId: userId,
      budgets: budgets.budgets,
      prefs: prefs,
    );

    final goals = ref.read(goalsProvider);
    await reminderService.checkGoals(
      userId: userId,
      goals: goals.goals,
      prefs: prefs,
    );
  } catch (_) {}
}
