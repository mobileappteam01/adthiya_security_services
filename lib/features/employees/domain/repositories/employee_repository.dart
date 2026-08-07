import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/employees/domain/entities/employees_page.dart';

/// Port for agent-assigned employee listing.
// ignore: one_member_abstracts -- intentional port for DIP / Injectable binding
abstract interface class EmployeeRepository {
  /// Fetches a page of assigned active employees.
  ///
  /// When [search] is non-null/non-empty, the backend filters by name, ID, or
  /// location (as supported by the API).
  Future<Result<EmployeesPage>> getEmployees({
    required int page,
    required int perPage,
    String? search,
  });
}
