import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/analytics/screens/analytics_dashboard_screen.dart';
import '../../features/analytics/screens/budget_analytics_screen.dart';
import '../../features/analytics/screens/category_analytics_screen.dart';
import '../../features/analytics/screens/goal_analytics_screen.dart';
import '../../features/analytics/screens/monthly_trend_screen.dart';
import '../../features/budgets/screens/add_budget_screen.dart';
import '../../features/budgets/screens/budget_dashboard_screen.dart';
import '../../features/budgets/screens/budget_history_screen.dart';
import '../../features/budgets/screens/edit_budget_screen.dart';
import '../../features/expenses/pages/expenses_placeholder.dart';
import '../../features/goals/screens/add_goal_screen.dart';
import '../../features/goals/screens/edit_goal_screen.dart';
import '../../features/goals/screens/goal_detail_screen.dart';
import '../../features/goals/screens/goals_screen.dart';
import '../../features/home/pages/home_dashboard.dart';
import '../../features/home/home_screen.dart';
import '../../features/notifications/screens/notification_center_screen.dart';
import '../../features/notifications/screens/notification_settings_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/settings/screens/about_screen.dart';
import '../../features/settings/screens/reports_screen.dart';
import '../../features/settings/screens/edit_profile_screen.dart';
import '../../features/settings/screens/profile_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/support_screen.dart';
import '../../features/splash/splash_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/forgot-password';
      final isSplash = state.matchedLocation == '/';

      if (authState.status == AuthStatus.unknown) return null;

      if (authState.status == AuthStatus.authenticated && isAuthRoute) {
        return '/home';
      }

      if (authState.status == AuthStatus.unauthenticated &&
          !isAuthRoute &&
          !isSplash) {
        return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeDashboard(),
                routes: [
                  GoRoute(
                    path: 'budget',
                    builder: (context, state) =>
                        const BudgetDashboardScreen(),
                    routes: [
                      GoRoute(
                        path: 'add',
                        builder: (context, state) =>
                            const AddBudgetScreen(),
                      ),
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) =>
                            const EditBudgetScreen(),
                      ),
                      GoRoute(
                        path: 'history',
                        builder: (context, state) =>
                            const BudgetHistoryScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/expenses',
                builder: (context, state) => const ExpensesPlaceholder(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/goals',
                builder: (context, state) => const GoalsScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (context, state) => const AddGoalScreen(),
                  ),
                  GoRoute(
                    path: ':goalId',
                    builder: (context, state) {
                      final goalId = state.pathParameters['goalId']!;
                      return GoalDetailScreen(goalId: goalId);
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final goalId = state.pathParameters['goalId']!;
                          return EditGoalScreen(goalId: goalId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (context, state) =>
                    const AnalyticsDashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'categories',
                    builder: (context, state) =>
                        const CategoryAnalyticsScreen(),
                  ),
                  GoRoute(
                    path: 'trends',
                    builder: (context, state) =>
                        const MonthlyTrendScreen(),
                  ),
                  GoRoute(
                    path: 'budget',
                    builder: (context, state) =>
                        const BudgetAnalyticsScreen(),
                  ),
                  GoRoute(
                    path: 'goals',
                    builder: (context, state) =>
                        const GoalAnalyticsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'profile',
                    builder: (context, state) => const ProfileScreen(),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) =>
                            const EditProfileScreen(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'about',
                    builder: (context, state) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'support',
                    builder: (context, state) => const SupportScreen(),
                  ),
                  GoRoute(
                    path: 'reports',
                    builder: (context, state) => const ReportsScreen(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    builder: (context, state) =>
                        const NotificationCenterScreen(),
                    routes: [
                      GoRoute(
                        path: 'prefs',
                        builder: (context, state) =>
                            const NotificationSettingsScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
