import 'package:adithya_security_services/app/config/app_config.dart';
import 'package:adithya_security_services/app/config/app_flavor.dart';

/// Process-wide accessor for the active [AppFlavor] and [AppConfig].
///
/// Call [initialize] once during bootstrap, before DI registration and
/// [runApp]. Features and infrastructure must read configuration through this
/// type (or DI) — never by hard-coding environment checks.
abstract final class AppEnvironment {
  static AppFlavor? _flavor;
  static AppConfig? _config;

  /// Whether [initialize] has completed successfully.
  static bool get isInitialized => _flavor != null && _config != null;

  /// Active flavor. Throws if [initialize] was not called.
  static AppFlavor get flavor {
    final value = _flavor;
    if (value == null) {
      throw StateError(
        'AppEnvironment has not been initialized. '
        'Call AppEnvironment.initialize() in bootstrap before runApp().',
      );
    }
    return value;
  }

  /// Active configuration. Throws if [initialize] was not called.
  static AppConfig get config {
    final value = _config;
    if (value == null) {
      throw StateError(
        'AppEnvironment has not been initialized. '
        'Call AppEnvironment.initialize() in bootstrap before runApp().',
      );
    }
    return value;
  }

  /// Convenience mirrors of [AppConfig] flags.
  static bool get enableLogging => config.enableLogging;
  static bool get enableCrashReporting => config.enableCrashReporting;
  static bool get enableAddGuard => config.enableAddGuard;
  static bool get enableReports => config.enableReports;
  static bool get enableExtraHours => config.enableExtraHours;
  static bool get enableNotifications => config.enableNotifications;
  static bool get enableGuardProfileCall => config.enableGuardProfileCall;
  static bool get enableGuardProfileMessage =>
      config.enableGuardProfileMessage;
  static bool get enableGuardProfileEdit => config.enableGuardProfileEdit;
  static bool get enableGuardIncidentReports =>
      config.enableGuardIncidentReports;
  static String get baseUrl => config.baseUrl;
  static String get storageBaseUrl => config.storageBaseUrl;
  static bool get isProduction => flavor == AppFlavor.production;
  static bool get isStaging => flavor == AppFlavor.staging;
  static bool get isDevelopment => flavor == AppFlavor.development;

  /// Initializes the environment for this process.
  ///
  /// [flavor] overrides resolver output (useful in tests). When omitted,
  /// [AppFlavorResolver.resolve] selects the flavor.
  static void initialize({AppFlavor? flavor}) {
    final resolved = AppFlavorResolver.resolve(override: flavor);
    _flavor = resolved;
    _config = AppConfig.forFlavor(resolved);
  }

  /// Test-only reset so suites can re-initialize cleanly.
  static void resetForTest() {
    _flavor = null;
    _config = null;
  }
}
