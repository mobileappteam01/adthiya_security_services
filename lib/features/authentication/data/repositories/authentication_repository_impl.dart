import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/core/storage/secure/secure_storage.dart';
import 'package:adithya_security_services/features/authentication/data/datasources/authentication_remote_datasource.dart';
import 'package:adithya_security_services/features/authentication/data/models/login_request_model.dart';
import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:adithya_security_services/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AuthenticationRepository)
class AuthenticationRepositoryImpl implements AuthenticationRepository {
  AuthenticationRepositoryImpl(
    this._remoteDataSource,
    this._secureStorage,
    this._exceptionMapper,
  );

  final AuthenticationRemoteDataSource _remoteDataSource;
  final SecureStorage _secureStorage;
  final ExceptionMapper _exceptionMapper;

  @override
  Future<Result<AuthenticatedUser>> login({
    required String mobile,
    required String password,
  }) {
    return _exceptionMapper.runGuarded(() async {
      final response = await _remoteDataSource.login(
        LoginRequestModel(
          mobile: mobile,
          password: password,
        ),
      );

      await _secureStorage.saveToken(response.token);
      return response.agent.toEntity();
    });
  }

  @override
  Future<Result<void>> logout() {
    return _exceptionMapper.runGuarded(() async {
      try {
        await _remoteDataSource.logout();
      } finally {
        await _secureStorage.clear();
      }
    });
  }
}
