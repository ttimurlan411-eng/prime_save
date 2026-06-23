class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String expenses = '/expenses';
  static const String goals = '/goals';
  static const String addGoal = '/goals/add';
  static String goalDetail(String id) => '/goals/$id';
  static String editGoal(String id) => '/goals/$id/edit';
  static const String analytics = '/analytics';
  static const String categoryAnalytics = '/analytics/categories';
  static const String monthlyTrends = '/analytics/trends';
  static const String budgetAnalytics = '/analytics/budget';
  static const String goalAnalytics = '/analytics/goals';
  static const String settings = '/settings';
  static const String profile = '/settings/profile';
  static const String editProfile = '/settings/profile/edit';
  static const String about = '/settings/about';
  static const String support = '/settings/support';
  static const String notificationCenter = '/settings/notifications';
  static const String notificationSettings =
      '/settings/notifications/prefs';
  static const String search = '/search';
  static const String reports = '/settings/reports';
}
