import 'package:adithya_security_services/core/error/failures/unknown_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class SetGuardAttendanceUseCase {
  SetGuardAttendanceUseCase(this._repository);

  final GuardsRepository _repository;

  Future<Result<GuardEmployee>> execute({
    required GuardEmployee employee,
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
    String? date,
  }) {
    if (status == GuardAttendanceStatus.unmarked) {
      return Future<Result<GuardEmployee>>.value(
        const FailureResult(
          UnknownFailure(
            message: 'Attendance status is required',
            code: 'invalid_attendance_status',
          ),
        ),
      );
    }

    if (status == GuardAttendanceStatus.present && shift == null) {
      return Future<Result<GuardEmployee>>.value(
        const FailureResult(
          UnknownFailure(
            message: 'Shift is required when marking Present.',
            code: 'shift_required',
          ),
        ),
      );
    }

    return _repository.setAttendance(
      employee: employee,
      status: status,
      shift: status == GuardAttendanceStatus.present ? shift : null,
      date: date ?? _todayIsoDate(),
    );
  }

  static String _todayIsoDate() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }
}
