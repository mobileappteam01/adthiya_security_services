import 'package:adithya_security_services/features/employees/domain/entities/employee.dart';
import 'package:equatable/equatable.dart';

/// Paginated employee list page returned by [EmployeeRepository].
final class EmployeesPage extends Equatable {
  const EmployeesPage({
    required this.employees,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final List<Employee> employees;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  bool get hasMore => currentPage < lastPage;

  @override
  List<Object?> get props => [
        employees,
        currentPage,
        lastPage,
        perPage,
        total,
      ];
}
