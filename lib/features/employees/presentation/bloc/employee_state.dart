import 'package:adithya_security_services/features/employees/domain/entities/employee.dart';
import 'package:equatable/equatable.dart';

sealed class EmployeeState extends Equatable {
  const EmployeeState();

  @override
  List<Object?> get props => const [];
}

final class EmployeeInitial extends EmployeeState {
  const EmployeeInitial();
}

final class EmployeeLoading extends EmployeeState {
  const EmployeeLoading();
}

final class EmployeeEmpty extends EmployeeState {
  const EmployeeEmpty({this.searchQuery = ''});

  final String searchQuery;

  @override
  List<Object?> get props => [searchQuery];
}

final class EmployeeFailure extends EmployeeState {
  const EmployeeFailure(this.message, {this.searchQuery = ''});

  final String message;
  final String searchQuery;

  @override
  List<Object?> get props => [message, searchQuery];
}

final class EmployeeLoaded extends EmployeeState {
  const EmployeeLoaded({
    required this.employees,
    required this.currentPage,
    required this.hasMore,
    required this.searchQuery,
    this.isRefreshing = false,
    this.isLoadingMore = false,
  });

  final List<Employee> employees;
  final int currentPage;
  final bool hasMore;
  final String searchQuery;
  final bool isRefreshing;
  final bool isLoadingMore;

  EmployeeLoaded copyWith({
    List<Employee>? employees,
    int? currentPage,
    bool? hasMore,
    String? searchQuery,
    bool? isRefreshing,
    bool? isLoadingMore,
  }) {
    return EmployeeLoaded(
      employees: employees ?? this.employees,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
        employees,
        currentPage,
        hasMore,
        searchQuery,
        isRefreshing,
        isLoadingMore,
      ];
}
