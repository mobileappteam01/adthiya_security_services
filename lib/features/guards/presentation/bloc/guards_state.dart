import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_event.dart';
import 'package:equatable/equatable.dart';

sealed class GuardsState extends Equatable {
  const GuardsState();

  @override
  List<Object?> get props => const [];
}

final class GuardsInitial extends GuardsState {
  const GuardsInitial();
}

final class GuardsLoading extends GuardsState {
  const GuardsLoading();
}

final class GuardsEmpty extends GuardsState {
  const GuardsEmpty({this.searchQuery = ''});

  final String searchQuery;

  @override
  List<Object?> get props => [searchQuery];
}

final class GuardsFailure extends GuardsState {
  const GuardsFailure(this.message, {this.searchQuery = ''});

  final String message;
  final String searchQuery;

  @override
  List<Object?> get props => [message, searchQuery];
}

final class GuardsLoaded extends GuardsState {
  const GuardsLoaded({
    required this.employees,
    required this.currentPage,
    required this.hasMore,
    required this.searchQuery,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.attendanceLoadingIds = const <int>{},
    this.overtimeLoadingIds = const <int>{},
    this.cardErrors = const <int, String>{},
  });

  final List<GuardEmployee> employees;
  final int currentPage;
  final bool hasMore;
  final String searchQuery;
  final bool isRefreshing;
  final bool isLoadingMore;
  final Set<int> attendanceLoadingIds;
  final Set<int> overtimeLoadingIds;
  final Map<int, String> cardErrors;

  GuardCardViewData? cardFor(int employeeId) {
    for (final employee in employees) {
      if (employee.id == employeeId) {
        return GuardCardViewData(
          employee: employee,
          todayAttendanceStatus: employee.attendanceStatus,
          todayShift: employee.todayShift,
          todayExtraHours: employee.overtimeHours,
          isAttendanceLoading: attendanceLoadingIds.contains(employeeId),
          isOvertimeLoading: overtimeLoadingIds.contains(employeeId),
          isTodayAttendanceLocked: employee.isTodayAttendanceLocked,
          errorMessage: cardErrors[employeeId],
        );
      }
    }
    return null;
  }

  GuardsLoaded copyWith({
    List<GuardEmployee>? employees,
    int? currentPage,
    bool? hasMore,
    String? searchQuery,
    bool? isRefreshing,
    bool? isLoadingMore,
    Set<int>? attendanceLoadingIds,
    Set<int>? overtimeLoadingIds,
    Map<int, String>? cardErrors,
  }) {
    return GuardsLoaded(
      employees: employees ?? this.employees,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      searchQuery: searchQuery ?? this.searchQuery,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      attendanceLoadingIds:
          attendanceLoadingIds ?? this.attendanceLoadingIds,
      overtimeLoadingIds: overtimeLoadingIds ?? this.overtimeLoadingIds,
      cardErrors: cardErrors ?? this.cardErrors,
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
        attendanceLoadingIds,
        overtimeLoadingIds,
        cardErrors,
      ];
}
