import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/app_update/data/datasources/app_update_remote_datasource.dart';
import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:adithya_security_services/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AppUpdateRepository)
class AppUpdateRepositoryImpl implements AppUpdateRepository {
  AppUpdateRepositoryImpl(
    this._remoteDataSource,
    this._exceptionMapper,
  );

  final AppUpdateRemoteDataSource _remoteDataSource;
  final ExceptionMapper _exceptionMapper;

  @override
  Future<Result<AppUpdateConfig>> getAppUpdate({required String platform}) {
    return _exceptionMapper.runGuarded(() async {
      final model = await _remoteDataSource.getAppUpdate(platform: platform);
      return model.toEntity();
    });
  }
}
