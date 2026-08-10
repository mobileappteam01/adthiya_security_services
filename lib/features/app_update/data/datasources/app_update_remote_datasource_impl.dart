import 'package:adithya_security_services/app/config/app_config.dart';
import 'package:adithya_security_services/core/error/exceptions/network_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unauthorized_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unknown_exception.dart';
import 'package:adithya_security_services/core/network/dio_client.dart';
import 'package:adithya_security_services/core/utils/media_url_resolver.dart';
import 'package:adithya_security_services/features/app_update/data/datasources/app_update_remote_datasource.dart';
import 'package:adithya_security_services/features/app_update/data/models/app_update_config_model.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

abstract final class AppUpdateApiPaths {
  static const String appUpdate = 'app-update';
}

@LazySingleton(as: AppUpdateRemoteDataSource)
class AppUpdateRemoteDataSourceImpl implements AppUpdateRemoteDataSource {
  AppUpdateRemoteDataSourceImpl(this._dioClient, this._appConfig);

  final DioClient _dioClient;
  final AppConfig _appConfig;

  @override
  Future<AppUpdateConfigModel> getAppUpdate({required String platform}) async {
    try {
      final response = await _dioClient.get<dynamic>(
        AppUpdateApiPaths.appUpdate,
        queryParameters: <String, dynamic>{'platform': platform},
      );
      final raw = response.data;
      if (raw is! Map) {
        throw const NetworkException(
          message: 'Empty app-update response',
          code: 'empty_app_update_response',
        );
      }

      return AppUpdateConfigModel.fromJson(
        Map<String, dynamic>.from(raw),
        resolveImageUrl: _resolveMediaUrl,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid app-update response format',
        code: 'app_update_parse_error',
        cause: error,
      );
    }
  }

  String? _resolveMediaUrl(String? path) {
    return MediaUrlResolver.resolve(
      path,
      storageBaseUrl: _appConfig.storageBaseUrl,
    );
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
