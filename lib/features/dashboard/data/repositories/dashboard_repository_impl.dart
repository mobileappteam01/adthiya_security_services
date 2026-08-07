import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:adithya_security_services/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: DashboardRepository)
class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(
    this._remoteDataSource,
    this._exceptionMapper,
  );

  final DashboardRemoteDataSource _remoteDataSource;
  final ExceptionMapper _exceptionMapper;

  @override
  Future<Result<DashboardSnapshot>> getDashboard() {
    return _exceptionMapper.runGuarded(() async {
      final model = await _remoteDataSource.getDashboard();
      return model.toEntity();
    });
  }
}
