import 'dart:convert';

import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/core/storage/local/hive_boxes.dart';
import 'package:adithya_security_services/core/storage/local/local_storage.dart';
import 'package:adithya_security_services/core/storage/secure/secure_storage.dart';
import 'package:adithya_security_services/features/authentication/data/datasources/authentication_remote_datasource.dart';
import 'package:adithya_security_services/features/authentication/data/models/authenticated_user_model.dart';
import 'package:adithya_security_services/features/authentication/data/models/login_request_model.dart';
import 'package:adithya_security_services/features/authentication/data/storage/auth_storage_keys.dart';
import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:adithya_security_services/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AuthenticationRepository)
class AuthenticationRepositoryImpl implements AuthenticationRepository {
  AuthenticationRepositoryImpl(
    this._remoteDataSource,
    this._secureStorage,
    this._localStorage,
    this._exceptionMapper,
  );

  final AuthenticationRemoteDataSource _remoteDataSource;
  final SecureStorage _secureStorage;
  final LocalStorage _localStorage;
  final ExceptionMapper _exceptionMapper;

  AuthenticatedUser? _cachedUser;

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
      await _persistUser(response.agent);

      final user = response.agent.toEntity();
      _cachedUser = user;
      return user;
    });
  }

  @override
  Future<Result<void>> logout() {
    return _exceptionMapper.runGuarded(() async {
      try {
        await _remoteDataSource.logout();
      } finally {
        _cachedUser = null;
        await _localStorage.delete(
          HiveBoxes.user,
          AuthStorageKeys.authenticatedUser,
        );
        await _secureStorage.clear();
      }
    });
  }

  @override
  Future<Result<bool>> hasActiveSession() {
    return _exceptionMapper.runGuarded(() async {
      final token = await _secureStorage.readToken();
      return token != null && token.trim().isNotEmpty;
    });
  }

  @override
  Future<Result<AuthenticatedUser?>> getCurrentUser() {
    return _exceptionMapper.runGuarded(() async {
      final cached = _cachedUser;
      if (cached != null) {
        return cached;
      }

      final raw = await _localStorage.read<String>(
        HiveBoxes.user,
        AuthStorageKeys.authenticatedUser,
      );
      if (raw == null || raw.trim().isEmpty) {
        return null;
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }

      final user = AuthenticatedUserModel.fromJson(
        Map<String, dynamic>.from(decoded),
      ).toEntity();
      _cachedUser = user;
      return user;
    });
  }

  Future<void> _persistUser(AuthenticatedUserModel agent) {
    return _localStorage.save<String>(
      HiveBoxes.user,
      AuthStorageKeys.authenticatedUser,
      jsonEncode(agent.toJson()),
    );
  }
}
