import 'package:adithya_security_services/core/error/failures/unknown_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class SaveGuardOvertimeUseCase {
  SaveGuardOvertimeUseCase(this._repository);

  final GuardsRepository _repository;

  Future<Result<GuardEmployee>> execute({
    required GuardEmployee employee,
    required double hours,
    String? date,
  }) {
    if (hours < 0) {
      return Future<Result<GuardEmployee>>.value(
        const FailureResult(
          UnknownFailure(
            message: 'Extra hours cannot be negative',
            code: 'invalid_overtime_hours',
          ),
        ),
      );
    }

    return _repository.saveOvertime(
      employee: employee,
      hours: hours,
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
