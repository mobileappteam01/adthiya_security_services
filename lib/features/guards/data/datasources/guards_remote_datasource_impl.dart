import 'package:adithya_security_services/app/config/app_config.dart';
import 'package:adithya_security_services/core/error/exceptions/network_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unauthorized_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unknown_exception.dart';
import 'package:adithya_security_services/core/network/dio_client.dart';
import 'package:adithya_security_services/features/guards/data/datasources/guards_remote_datasource.dart';
import 'package:adithya_security_services/features/guards/data/models/guard_employee_detail_model.dart';
import 'package:adithya_security_services/features/guards/data/models/guards_list_response_model.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Canonical Guards / employees API paths (relative to [AppConfig.baseUrl]).
abstract final class GuardsApiPaths {
  static const String employees = 'employees';

  static String employeeDetail(int employeeId) => 'employees/$employeeId';

  static String attendance(int employeeId) =>
      'employees/$employeeId/attendance';

  static String attendanceForDate(int employeeId, String date) =>
      'employees/$employeeId/attendance/$date';

  static String overtime(int employeeId) => 'employees/$employeeId/overtime';

  static String overtimeForDate(int employeeId, String date) =>
      'employees/$employeeId/overtime/$date';
}

@LazySingleton(as: GuardsRemoteDataSource)
class GuardsRemoteDataSourceImpl implements GuardsRemoteDataSource {
  GuardsRemoteDataSourceImpl(this._dioClient, this._appConfig);

  final DioClient _dioClient;
  final AppConfig _appConfig;

  @override
  Future<GuardsListResponseModel> getEmployees({
    required int page,
    required int perPage,
    String? search,
  }) async {
    try {
      final response = await _dioClient.get<dynamic>(
        GuardsApiPaths.employees,
        queryParameters: <String, dynamic>{
          'page': page,
          'per_page': perPage,
          if (search != null && search.isNotEmpty) 'search': search,
        },
      );

      return GuardsListResponseModel.fromJson(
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

  @override
  Future<GuardEmployeeDetailModel> getEmployeeDetail(int employeeId) async {
    try {
      final response = await _dioClient.get<dynamic>(
        GuardsApiPaths.employeeDetail(employeeId),
      );
      final raw = response.data;
      if (raw is! Map) {
        throw const NetworkException(
          message: 'Empty employee detail response',
          code: 'empty_employee_detail',
        );
      }
      return GuardEmployeeDetailModel.fromJson(
        Map<String, dynamic>.from(raw),
        resolvePhotoUrl: _resolvePhotoUrl,
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid employee detail response format',
        code: 'employee_detail_parse_error',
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
  /// Builds the attendance request body matching the Agent API contract.
  ///
  /// Present requires `shift`; absent omits `shift` (backend stores null).
  static Map<String, dynamic> attendancePayload({
    required String date,
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
    bool includeDate = true,
  }) {
    final payload = <String, dynamic>{
      if (includeDate) 'date': date,
      'status': switch (status) {
        GuardAttendanceStatus.present => 'present',
        GuardAttendanceStatus.absent => 'absent',
        GuardAttendanceStatus.unmarked =>
          throw const UnknownException(
            message: 'Cannot submit unmarked attendance',
            code: 'invalid_attendance_status',
          ),
      },
    };

    if (status == GuardAttendanceStatus.present) {
      payload['shift'] = shift?.apiValue;
    }

    return payload;
  }

  @override
  Future<void> createAttendance({
    required int employeeId,
    required String date,
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
  }) async {
    try {
      await _dioClient.post<dynamic>(
        GuardsApiPaths.attendance(employeeId),
        data: attendancePayload(
          date: date,
          status: status,
          shift: shift,
        ),
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<void> updateAttendance({
    required int employeeId,
    required String date,
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
  }) async {
    try {
      await _dioClient.put<dynamic>(
        GuardsApiPaths.attendanceForDate(employeeId, date),
        data: attendancePayload(
          date: date,
          status: status,
          shift: shift,
          includeDate: false,
        ),
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<void> createOvertime({
    required int employeeId,
    required String date,
    required double hours,
  }) async {
    try {
      await _dioClient.post<dynamic>(
        GuardsApiPaths.overtime(employeeId),
        data: <String, dynamic>{
          'date': date,
          'hours': hours,
        },
      );
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  @override
  Future<void> updateOvertime({
    required int employeeId,
    required String date,
    required double hours,
  }) async {
    try {
      await _dioClient.put<dynamic>(
        GuardsApiPaths.overtimeForDate(employeeId, date),
        data: <String, dynamic>{
          'hours': hours,
        },
      );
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
