import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:equatable/equatable.dart';

/// Paginated guards / employees list page.
final class GuardsPageResult extends Equatable {
  const GuardsPageResult({
    required this.employees,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final List<GuardEmployee> employees;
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
