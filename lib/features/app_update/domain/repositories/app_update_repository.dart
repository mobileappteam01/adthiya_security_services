import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';

/// Port for fetching public app-update configuration.
abstract interface class AppUpdateRepository {
  Future<Result<AppUpdateConfig>> getAppUpdate({required String platform});
}
