import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:equatable/equatable.dart';

final class AppUpdateConfigModel extends Equatable {
  const AppUpdateConfigModel({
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

  factory AppUpdateConfigModel.fromJson(
    Map<String, dynamic> json, {
    required String? Function(String?) resolveImageUrl,
  }) {
    final data = json['data'];
    final root = data is Map<String, dynamic>
        ? data
        : (data is Map ? Map<String, dynamic>.from(data) : json);

    return AppUpdateConfigModel(
      imageUrl: resolveImageUrl(_readOptionalString(root['image'])),
      title: _readString(root['title'], fallback: 'Update available'),
      description: _readString(
        root['description'],
        fallback: 'A new version of the app is available.',
      ),
      version: _readString(root['version'], fallback: '0.0.0'),
      forceUpdate: _readBool(root['force_update']),
      updateTo: _readString(root['update_to'], fallback: 'both'),
      appliesToPlatform: _readBool(
        root['applies_to_platform'],
        defaultValue: true,
      ),
      storeUrl: _readOptionalString(root['store_url']),
      androidLink: _readOptionalString(root['android_link']),
      iosLink: _readOptionalString(root['ios_link']),
      submitText: _readString(root['submit_text'], fallback: 'Update Now'),
      ignoreText: _readString(root['ignore_text'], fallback: 'Later'),
    );
  }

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

  AppUpdateConfig toEntity() {
    return AppUpdateConfig(
      imageUrl: imageUrl,
      title: title,
      description: description,
      version: version,
      forceUpdate: forceUpdate,
      updateTo: updateTo,
      appliesToPlatform: appliesToPlatform,
      storeUrl: storeUrl,
      androidLink: androidLink,
      iosLink: iosLink,
      submitText: submitText,
      ignoreText: ignoreText,
    );
  }

  static String _readString(Object? value, {required String fallback}) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return fallback;
  }

  static String? _readOptionalString(Object? value) {
    if (value == null) {
      return null;
    }
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static bool _readBool(Object? value, {bool defaultValue = false}) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == '0') {
        return false;
      }
    }
    return defaultValue;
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
