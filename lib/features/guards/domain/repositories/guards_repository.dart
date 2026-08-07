import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guards_page_result.dart';

/// Port for Guards directory operations (list, detail, attendance, overtime).
abstract interface class GuardsRepository {
  Future<Result<GuardsPageResult>> getEmployees({
    required int page,
    required int perPage,
    String? search,
  });

  Future<Result<GuardEmployeeDetail>> getEmployeeDetail(int employeeId);

  /// Marks or updates attendance for [employee] on [date] (yyyy-MM-dd).
  ///
  /// [shift] is required when [status] is present; omitted/null when absent.
  Future<Result<GuardEmployee>> setAttendance({
    required GuardEmployee employee,
    required GuardAttendanceStatus status,
    required String date,
    GuardAttendanceShift? shift,
  });

  /// Creates or updates overtime hours for [employee] on [date] (yyyy-MM-dd).
  Future<Result<GuardEmployee>> saveOvertime({
    required GuardEmployee employee,
    required double hours,
    required String date,
  });
}
