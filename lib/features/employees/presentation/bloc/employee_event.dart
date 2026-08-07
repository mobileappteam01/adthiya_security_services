import 'package:equatable/equatable.dart';

sealed class EmployeeEvent extends Equatable {
  const EmployeeEvent();

  @override
  List<Object?> get props => const [];
}

/// Initial load / hard reset of the employee list.
final class EmployeeListRequested extends EmployeeEvent {
  const EmployeeListRequested({this.search});

  final String? search;

  @override
  List<Object?> get props => [search];
}

/// Pull-to-refresh (keeps current search query unless overridden).
final class EmployeeListRefreshed extends EmployeeEvent {
  const EmployeeListRefreshed({this.search});

  final String? search;

  @override
  List<Object?> get props => [search];
}

/// Updates search query and reloads from page 1.
final class EmployeeSearchChanged extends EmployeeEvent {
  const EmployeeSearchChanged(this.search);

  final String search;

  @override
  List<Object?> get props => [search];
}

/// Loads the next page when pagination has more results.
final class EmployeeListLoadMoreRequested extends EmployeeEvent {
  const EmployeeListLoadMoreRequested();
}
