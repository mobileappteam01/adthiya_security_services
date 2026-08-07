import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/data/datasources/guards_remote_datasource.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guards_page_result.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: GuardsRepository)
class GuardsRepositoryImpl implements GuardsRepository {
  GuardsRepositoryImpl(
    this._remoteDataSource,
    this._exceptionMapper,
  );

  final GuardsRemoteDataSource _remoteDataSource;
  final ExceptionMapper _exceptionMapper;

  @override
  Future<Result<GuardsPageResult>> getEmployees({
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

  @override
  Future<Result<GuardEmployeeDetail>> getEmployeeDetail(int employeeId) {
    return _exceptionMapper.runGuarded(() async {
      final model = await _remoteDataSource.getEmployeeDetail(employeeId);
      return model.toEntity();
    });
  }

  @override
  Future<Result<GuardEmployee>> setAttendance({
    required GuardEmployee employee,
    required GuardAttendanceStatus status,
    required String date,
    GuardAttendanceShift? shift,
  }) {
    return _exceptionMapper.runGuarded(() async {
      // Backend POST attendance is an upsert. Prefer POST always — PUT returns
      // 404 when no row exists yet (common when local flags disagree with server).
      await _remoteDataSource.createAttendance(
        employeeId: employee.id,
        date: date,
        status: status,
        shift: shift,
      );

      final isPresent = status == GuardAttendanceStatus.present;
      final dayStatus = isPresent
          ? GuardAttendanceDayStatus.present
          : GuardAttendanceDayStatus.absent;
      final resolvedShift = isPresent ? shift : null;

      return employee.copyWith(
        attendanceStatus: status,
        todayShift: resolvedShift,
        clearTodayShift: !isPresent,
        hasAttendanceRecord: true,
        attendance: [
          GuardAttendanceRecord(
            date: date,
            status: dayStatus,
            shift: resolvedShift,
            extraHours: employee.overtimeHours,
          ),
          ...employee.attendance.where((item) => item.date != date),
        ],
      );
    });
  }

  @override
  Future<Result<GuardEmployee>> saveOvertime({
    required GuardEmployee employee,
    required double hours,
    required String date,
  }) {
    return _exceptionMapper.runGuarded(() async {
      // Backend POST overtime is an upsert. Prefer POST always — PUT returns
      // 404 when no overtime_entries row exists (e.g. attendance.extra_hours is 0).
      await _remoteDataSource.createOvertime(
        employeeId: employee.id,
        date: date,
        hours: hours,
      );

      return employee.copyWith(
        overtimeHours: hours,
        hasOvertimeRecord: true,
        attendance: [
          for (final item in employee.attendance)
            if (item.date == date)
              item.copyWith(extraHours: hours)
            else
              item,
          if (!employee.attendance.any((item) => item.date == date) &&
              employee.hasAttendanceRecord)
            GuardAttendanceRecord(
              date: date,
              status: employee.attendanceStatus == GuardAttendanceStatus.present
                  ? GuardAttendanceDayStatus.present
                  : GuardAttendanceDayStatus.absent,
              shift: employee.todayShift,
              extraHours: hours,
            ),
        ],
      );
    });
  }
}
