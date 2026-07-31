/// Build / deployment flavor for the application.
///
/// Select the flavor at bootstrap. Do not branch on string literals elsewhere —
/// use [AppEnvironment.flavor] or inject [AppFlavor] via DI.
enum AppFlavor {
  development,
  staging,
  production;

  /// Human-readable label for logs and debug UI.
  String get displayName => switch (this) {
        AppFlavor.development => 'Development',
        AppFlavor.staging => 'Staging',
        AppFlavor.production => 'Production',
      };

  /// Short code suitable for future `--dart-define` values.
  String get defineValue => name;

  /// Parses a flavor from a define / CI string. Returns `null` if unknown.
  static AppFlavor? tryParse(String value) {
    final normalized = value.trim().toLowerCase();
    return switch (normalized) {
      'development' || 'dev' => AppFlavor.development,
      'staging' || 'stg' || 'stage' => AppFlavor.staging,
      'production' || 'prod' => AppFlavor.production,
      _ => null,
    };
  }
}

/// Resolves which [AppFlavor] should run.
///
/// Extension point for `--dart-define`, Xcode schemes, Android productFlavors,
/// and CI matrix builds. Today this defaults to development when no override
/// is supplied.
abstract final class AppFlavorResolver {
  /// Compile-time key reserved for future `--dart-define=FLAVOR=staging`.
  ///
  /// Not read yet — kept here so call sites and CI docs share one name.
  static const String dartDefineKey = 'FLAVOR';

  /// Resolves the active flavor.
  ///
  /// Resolution order (future-complete):
  /// 1. Explicit [override] (tests / bootstrap argument)
  /// 2. `--dart-define=FLAVOR=...` via [String.fromEnvironment]
  /// 3. Default: [AppFlavor.development]
  static AppFlavor resolve({AppFlavor? override}) {
    if (override != null) {
      return override;
    }

    // Future --dart-define integration (intentionally inactive for now):
    // const defined = String.fromEnvironment(
    //   AppFlavorResolver.dartDefineKey,
    //   defaultValue: '',
    // );
    // final parsed = AppFlavor.tryParse(defined);
    // if (parsed != null) return parsed;

    return AppFlavor.development;
  }
}
