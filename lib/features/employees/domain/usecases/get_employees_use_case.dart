import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/employees/domain/entities/employees_page.dart';
import 'package:adithya_security_services/features/employees/domain/repositories/employee_repository.dart';
import 'package:injectable/injectable.dart';

/// Loads a paginated page of employees assigned to the authenticated agent.
@injectable
class GetEmployeesUseCase {
  GetEmployeesUseCase(this._employeeRepository);

  final EmployeeRepository _employeeRepository;

  static const int defaultPerPage = 15;

  Future<Result<EmployeesPage>> execute({
    int page = 1,
    int perPage = defaultPerPage,
    String? search,
  }) {
    final normalizedPage = page < 1 ? 1 : page;
    final normalizedPerPage = perPage < 1 ? defaultPerPage : perPage;
    final query = search?.trim();

    return _employeeRepository.getEmployees(
      page: normalizedPage,
      perPage: normalizedPerPage,
      search: (query == null || query.isEmpty) ? null : query,
    );
  }
}
