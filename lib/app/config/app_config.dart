import 'package:adithya_security_services/app/config/app_flavor.dart';
import 'package:equatable/equatable.dart';

/// Immutable, non-secret runtime configuration for a given [AppFlavor].
///
/// Secrets (API keys, client secrets, signing material) must never appear here.
/// Inject them at runtime from secure backend / CI secret stores instead.
final class AppConfig extends Equatable {
  const AppConfig({
    required this.flavor,
    required this.appName,
    required this.baseUrl,
    required this.apiTimeout,
    required this.enableLogging,
    required this.enableCrashReporting,
  });

  /// Builds the canonical config for [flavor].
  factory AppConfig.forFlavor(AppFlavor flavor) {
    return switch (flavor) {
      AppFlavor.development => const AppConfig(
          flavor: AppFlavor.development,
          appName: 'Adithya Security (Dev)',
          baseUrl: 'http://10.43.254.111:8000/api/v1/agent/',
          apiTimeout: Duration(seconds: 60),
          enableLogging: true,
          enableCrashReporting: false,
        ),
      AppFlavor.staging => const AppConfig(
          flavor: AppFlavor.staging,
          appName: 'Adithya Security (Staging)',
          baseUrl: 'https://staging-api.adithya-security.example',
          apiTimeout: Duration(seconds: 45),
          enableLogging: true,
          enableCrashReporting: true,
        ),
      AppFlavor.production => const AppConfig(
          flavor: AppFlavor.production,
          appName: 'Adithya Security Services',
          baseUrl: 'https://api.adithya-security.example',
          apiTimeout: Duration(seconds: 30),
          enableLogging: false,
          enableCrashReporting: true,
        ),
    };
  }

  final AppFlavor flavor;
  final String appName;
  final String baseUrl;
  final Duration apiTimeout;
  final bool enableLogging;
  final bool enableCrashReporting;

  @override
  List<Object?> get props => [
        flavor,
        appName,
        baseUrl,
        apiTimeout,
        enableLogging,
        enableCrashReporting,
      ];
}
