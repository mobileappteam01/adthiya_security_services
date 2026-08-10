import 'package:adithya_security_services/features/app_update/domain/services/app_version_provider.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

@LazySingleton(as: AppVersionProvider)
class PackageInfoAppVersionProvider implements AppVersionProvider {
  @override
  Future<String> currentVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }
}
