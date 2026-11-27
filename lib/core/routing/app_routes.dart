/// Every route path in the app.
class AppRoutes {
  AppRoutes._();

  // Before login
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String profileSetup = '/profile-setup';

  // Bottom navigation tabs
  static const String home = '/home';
  static const String history = '/history';
  static const String profile = '/profile';

  // Never displayed: keeps the 4-branch bottom bar order (Home, Scan,
  // History, Profile). The Scan tab opens [scan] instead of this branch.
  static const String scanTabPlaceholder = '/scan-tab';

  // Scan flow (full screen, outside the bottom bar)
  static const String scan = '/scan';
  static const String scanPreview = '/scan/preview';
  static const String scanProcessing = '/scan/processing';
  static const String scanReview = '/scan/review';
  static const String scanResult = '/scan/result';

  // Opened on top of the Profile tab
  static const String editProfile = '/profile/edit';
  static const String settings = '/profile/settings';

  static String historyDetail(String id) => '/history/$id';
}