import 'package:adithya_security_services/app/config/app_config.dart';
import 'package:adithya_security_services/core/error/exceptions/network_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unauthorized_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unknown_exception.dart';
import 'package:adithya_security_services/core/network/dio_client.dart';
import 'package:adithya_security_services/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:adithya_security_services/features/dashboard/data/models/dashboard_snapshot_model.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

abstract final class DashboardApiPaths {
  static const String dashboard = 'dashboard';
}

@LazySingleton(as: DashboardRemoteDataSource)
class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  DashboardRemoteDataSourceImpl(this._dioClient, this._appConfig);

  final DioClient _dioClient;
  final AppConfig _appConfig;

  @override
  Future<DashboardSnapshotModel> getDashboard() async {
    try {
      final response = await _dioClient.get<dynamic>(DashboardApiPaths.dashboard);
      final raw = response.data;
      if (raw is! Map) {
        throw const NetworkException(
          message: 'Empty dashboard response',
          code: 'empty_dashboard_response',
        );
      }

      return DashboardSnapshotModel.fromJson(
        Map<String, dynamic>.from(raw),
        resolvePhotoUrl: _resolvePhotoUrl,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid dashboard response format',
        code: 'dashboard_parse_error',
        cause: error,
      );
    }
  }

  String? _resolvePhotoUrl(String? path) {
    if (path == null || path.trim().isEmpty) {
      return null;
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final origin = _appConfig.baseUrl.replaceFirst(
      RegExp(r'/api/v1/agent/?$'),
      '',
    );
    if (path.startsWith('/')) {
      return '$origin$path';
    }
    return '$origin/$path';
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
