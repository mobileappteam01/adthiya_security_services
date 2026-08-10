/// Provides the platform query value for `GET /app-update`.
abstract interface class AppPlatformProvider {
  /// `android` or `ios`.
  String get appUpdatePlatform;
}
