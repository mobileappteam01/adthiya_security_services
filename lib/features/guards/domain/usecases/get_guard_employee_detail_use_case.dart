import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetGuardEmployeeDetailUseCase {
  GetGuardEmployeeDetailUseCase(this._repository);

  final GuardsRepository _repository;

  Future<Result<GuardEmployeeDetail>> execute(int employeeId) {
    return _repository.getEmployeeDetail(employeeId);
  }
}
