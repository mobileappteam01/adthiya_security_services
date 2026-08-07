import 'package:adithya_security_services/core/error/exceptions/network_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unauthorized_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unknown_exception.dart';
import 'package:adithya_security_services/core/network/dio_client.dart';
import 'package:adithya_security_services/features/employees/data/datasources/employee_remote_datasource.dart';
import 'package:adithya_security_services/features/employees/data/models/employees_list_response_model.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Canonical employee API paths (relative to [AppConfig.baseUrl]).
abstract final class EmployeeApiPaths {
  static const String employees = 'employees';
}

@LazySingleton(as: EmployeeRemoteDataSource)
class EmployeeRemoteDataSourceImpl implements EmployeeRemoteDataSource {
  EmployeeRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<EmployeesListResponseModel> getEmployees({
    required int page,
    required int perPage,
    String? search,
  }) async {
    try {
      final response = await _dioClient.get<dynamic>(
        EmployeeApiPaths.employees,
        queryParameters: <String, dynamic>{
          'page': page,
          'per_page': perPage,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );

      return EmployeesListResponseModel.fromJson(
        response.data,
        requestedPage: page,
        requestedPerPage: perPage,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid employees response format',
        code: 'employees_parse_error',
        cause: error,
      );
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
