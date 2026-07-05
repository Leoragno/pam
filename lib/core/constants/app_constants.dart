abstract final class AppConstants {
  static const double defaultLatitude = 41.9028;
  static const double defaultLongitude = 12.4964;
  static const double defaultZoom = 14.0;
  static const double minZoom = 3.0;
  static const double maxZoom = 18.0;
  static const double clusterMaxZoom = 14.0;
  static const int maxPoisPerRequest = 200;
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String themeModeKey = 'theme_mode';
  static const String searchHistoryKey = 'search_history';
  static const String mapStyleKey = 'map_style';
  static const int maxSearchHistory = 10;
  static const Duration requestCooldown = Duration(seconds: 30);
}
