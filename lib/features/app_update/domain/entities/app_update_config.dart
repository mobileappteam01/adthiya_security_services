import 'package:equatable/equatable.dart';

/// Remote app-update configuration from `GET /app-update`.
final class AppUpdateConfig extends Equatable {
  const AppUpdateConfig({
    required this.title,
    required this.description,
    required this.version,
    required this.forceUpdate,
    required this.updateTo,
    required this.appliesToPlatform,
    required this.submitText,
    required this.ignoreText,
    this.imageUrl,
    this.storeUrl,
    this.androidLink,
    this.iosLink,
  });

  final String? imageUrl;
  final String title;
  final String description;
  final String version;
  final bool forceUpdate;
  final String updateTo;
  final bool appliesToPlatform;
  final String? storeUrl;
  final String? androidLink;
  final String? iosLink;
  final String submitText;
  final String ignoreText;

  /// Preferred store URI for the current platform.
  String? get effectiveStoreUrl {
    final preferred = storeUrl?.trim();
    if (preferred != null && preferred.isNotEmpty) {
      return preferred;
    }
    final android = androidLink?.trim();
    if (android != null && android.isNotEmpty) {
      return android;
    }
    final ios = iosLink?.trim();
    if (ios != null && ios.isNotEmpty) {
      return ios;
    }
    return null;
  }

  @override
  List<Object?> get props => [
        imageUrl,
        title,
        description,
        version,
        forceUpdate,
        updateTo,
        appliesToPlatform,
        storeUrl,
        androidLink,
        iosLink,
        submitText,
        ignoreText,
      ];
}

/// Prompt to show when the installed build is behind [config.version].
final class AppUpdatePrompt extends Equatable {
  const AppUpdatePrompt({
    required this.config,
    required this.currentVersion,
  });

  final AppUpdateConfig config;
  final String currentVersion;

  bool get isForceUpdate => config.forceUpdate;

  @override
  List<Object?> get props => [config, currentVersion];
}
