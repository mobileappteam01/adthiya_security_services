import 'package:adithya_security_services/features/app_update/data/models/app_update_config_model.dart';

/// Remote contract for the public app-update API.
abstract interface class AppUpdateRemoteDataSource {
  Future<AppUpdateConfigModel> getAppUpdate({required String platform});
}
