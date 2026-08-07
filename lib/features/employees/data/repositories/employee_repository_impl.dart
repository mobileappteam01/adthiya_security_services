import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/employees/data/datasources/employee_remote_datasource.dart';
import 'package:adithya_security_services/features/employees/domain/entities/employees_page.dart';
import 'package:adithya_security_services/features/employees/domain/repositories/employee_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: EmployeeRepository)
class EmployeeRepositoryImpl implements EmployeeRepository {
  EmployeeRepositoryImpl(
    this._remoteDataSource,
    this._exceptionMapper,
  );

  final EmployeeRemoteDataSource _remoteDataSource;
  final ExceptionMapper _exceptionMapper;

  @override
  Future<Result<EmployeesPage>> getEmployees({
    required int page,
    required int perPage,
    String? search,
  }) {
    return _exceptionMapper.runGuarded(() async {
      final response = await _remoteDataSource.getEmployees(
        page: page,
        perPage: perPage,
        search: search,
      );
      return response.toEntity();
    });
  }
}
