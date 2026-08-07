import 'package:adithya_security_services/features/guards/data/models/guard_employee_detail_model.dart';
import 'package:adithya_security_services/features/guards/data/models/guards_list_response_model.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';

/// Remote contract for Guards directory APIs.
abstract interface class GuardsRemoteDataSource {
  Future<GuardsListResponseModel> getEmployees({
    required int page,
    required int perPage,
    String? search,
  });

  Future<GuardEmployeeDetailModel> getEmployeeDetail(int employeeId);

  Future<void> createAttendance({
    required int employeeId,
    required String date,
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
  });

  Future<void> updateAttendance({
    required int employeeId,
    required String date,
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
  });

  Future<void> createOvertime({
    required int employeeId,
    required String date,
    required double hours,
  });

  Future<void> updateOvertime({
    required int employeeId,
    required String date,
    required double hours,
  });
}
