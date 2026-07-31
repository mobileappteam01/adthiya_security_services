import 'package:adithya_security_services/core/error/exceptions/network_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unauthorized_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unknown_exception.dart';
import 'package:adithya_security_services/core/network/dio_client.dart';
import 'package:adithya_security_services/features/authentication/data/datasources/authentication_remote_datasource.dart';
import 'package:adithya_security_services/features/authentication/data/models/login_request_model.dart';
import 'package:adithya_security_services/features/authentication/data/models/login_response_model.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Canonical agent auth API paths (relative to [AppConfig.baseUrl]).
abstract final class AuthenticationApiPaths {
  static const String login = 'login';
  static const String logout = 'logout';
}

@LazySingleton(as: AuthenticationRemoteDataSource)
class AuthenticationRemoteDataSourceImpl
    implements AuthenticationRemoteDataSource {
  AuthenticationRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    try {
      final response = await _dioClient.post<dynamic>(
        AuthenticationApiPaths.login,
        data: request.toJson(),
      );

      final raw = response.data;
      if (raw is! Map) {
        throw const NetworkException(
          message: 'Empty login response',
          code: 'empty_login_response',
        );
      }

      final model = LoginResponseModel.fromJson(
        Map<String, dynamic>.from(raw),
      );
      if (!model.success || model.token.isEmpty) {
        throw const NetworkException(
          message: 'Login failed',
          code: 'login_unsuccessful',
        );
      }

      return model;
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid login response format',
        code: 'login_parse_error',
        cause: error,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dioClient.post<void>(AuthenticationApiPaths.logout);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  Never _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = _responseMessage(error) ?? error.message ?? 'Network error';

    if (statusCode == 401 || statusCode == 403) {
      throw UnauthorizedException(
        message: message,
        code: statusCode != null ? 'http_$statusCode' : error.type.name,
        statusCode: statusCode,
        cause: error,
      );
    }

    throw NetworkException(
      message: message,
      code: statusCode != null ? 'http_$statusCode' : error.type.name,
      statusCode: statusCode,
      cause: error,
    );
  }

  String? _responseMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'] ?? data['error'] ?? data['detail'];
      if (message != null) {
        return message.toString();
      }
    }
    if (data is String && data.trim().isNotEmpty) {
      return data;
    }
    return null;
  }
}
