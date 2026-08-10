import 'dart:io' show Platform;

import 'package:adithya_security_services/features/app_update/domain/services/app_platform_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppPlatformProvider)
class DeviceAppPlatformProvider implements AppPlatformProvider {
  @override
  String get appUpdatePlatform {
    if (kIsWeb) {
      return 'android';
    }
    return Platform.isIOS ? 'ios' : 'android';
  }
}
