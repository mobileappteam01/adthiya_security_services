import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:adithya_security_services/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetAppUpdateUseCase {
  GetAppUpdateUseCase(this._repository);

  final AppUpdateRepository _repository;

  Future<Result<AppUpdateConfig>> execute({required String platform}) {
    return _repository.getAppUpdate(platform: platform);
  }
}
