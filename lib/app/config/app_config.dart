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
    required this.storageBaseUrl,
    required this.apiTimeout,
    required this.enableLogging,
    required this.enableCrashReporting,
    required this.enableAddGuard,
    required this.enableReports,
    required this.enableExtraHours,
    required this.enableNotifications,
    required this.enableGuardProfileCall,
    required this.enableGuardProfileMessage,
    required this.enableGuardProfileEdit,
    required this.enableGuardIncidentReports,
  });

  /// Builds the canonical config for [flavor].
  factory AppConfig.forFlavor(AppFlavor flavor) {
    return switch (flavor) {
      AppFlavor.development => const AppConfig(
          flavor: AppFlavor.development,
          appName: 'Adithya Security (Dev)',
          baseUrl: 'https://prodemo.in/adithya/api/v1/agent/',
          storageBaseUrl: 'https://prodemo.in/adithya/storage/',
          apiTimeout: Duration(seconds: 60),
          enableLogging: true,
          enableCrashReporting: false,
          enableAddGuard: false,
          enableReports: false,
          enableExtraHours: false,
          enableNotifications: false,
          enableGuardProfileCall: false,
          enableGuardProfileMessage: false,
          enableGuardProfileEdit: false,
          enableGuardIncidentReports: false,
        ),
      AppFlavor.staging => const AppConfig(
          flavor: AppFlavor.staging,
          appName: 'Adithya Security (Staging)',
          baseUrl: 'https://staging-api.adithya-security.example',
          storageBaseUrl: 'https://prodemo.in/adithya/storage/',
          apiTimeout: Duration(seconds: 45),
          enableLogging: true,
          enableCrashReporting: true,
          enableAddGuard: false,
          enableReports: false,
          enableExtraHours: false,
          enableNotifications: false,
          enableGuardProfileCall: false,
          enableGuardProfileMessage: false,
          enableGuardProfileEdit: false,
          enableGuardIncidentReports: false,
        ),
      AppFlavor.production => const AppConfig(
          flavor: AppFlavor.production,
          appName: 'Adithya Security Services',
          baseUrl: 'https://api.adithya-security.example',
          storageBaseUrl: 'https://prodemo.in/adithya/storage/',
          apiTimeout: Duration(seconds: 30),
          enableLogging: false,
          enableCrashReporting: true,
          enableAddGuard: false,
          enableReports: false,
          enableExtraHours: false,
          enableNotifications: false,
          enableGuardProfileCall: false,
          enableGuardProfileMessage: false,
          enableGuardProfileEdit: false,
          enableGuardIncidentReports: false,
        ),
    };
  }

  final AppFlavor flavor;
  final String appName;
  final String baseUrl;

  /// Absolute base for backend media (`photo_url`, app-update `image`, etc.).
  ///
  /// Example: `https://prodemo.in/adithya/storage/`
  final String storageBaseUrl;
  final Duration apiTimeout;
  final bool enableLogging;
  final bool enableCrashReporting;

  /// Whether the Add Guard FAB is available in the agent bottom nav.
  final bool enableAddGuard;

  /// Whether the Reports tab is available in the agent bottom nav.
  final bool enableReports;

  /// Whether extra-hours editing is shown on employee / personnel cards.
  final bool enableExtraHours;

  /// Whether the dashboard notifications icon / route is available.
  final bool enableNotifications;

  /// Whether Call is shown on the guard profile header.
  final bool enableGuardProfileCall;

  /// Whether Message is shown on the guard profile header.
  final bool enableGuardProfileMessage;

  /// Whether Edit is shown on the guard contact card.
  final bool enableGuardProfileEdit;

  /// Whether the Incident Reports Trend chart is shown on guard profile.
  final bool enableGuardIncidentReports;

  @override
  List<Object?> get props => [
        flavor,
        appName,
        baseUrl,
        storageBaseUrl,
        apiTimeout,
        enableLogging,
        enableCrashReporting,
        enableAddGuard,
        enableReports,
        enableExtraHours,
        enableNotifications,
        enableGuardProfileCall,
        enableGuardProfileMessage,
        enableGuardProfileEdit,
        enableGuardIncidentReports,
      ];
}
