import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_state.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/personnel_filter_bar.dart';

/// Whether [employee] matches the active [filter] chip.
bool employeeMatchesPersonnelFilter(
  GuardEmployee employee,
  PersonnelFilter filter,
) {
  return switch (filter) {
    PersonnelFilter.all => true,
    PersonnelFilter.present =>
      employee.attendanceStatus == GuardAttendanceStatus.present,
    PersonnelFilter.absent =>
      employee.attendanceStatus == GuardAttendanceStatus.absent,
  };
}

/// Employee IDs visible for [filter] (order preserved).
List<int> filteredGuardIds(
  List<GuardEmployee> employees,
  PersonnelFilter filter,
) {
  return employees
      .where((e) => employeeMatchesPersonnelFilter(e, filter))
      .map((e) => e.id)
      .toList();
}

/// Whether the Guards list shell (filter IDs / empty state) must rebuild.
///
/// Attendance status changes must trigger a rebuild so Present / Absent chips
/// stay in sync without leaving the page.
bool guardsListShellChanged(GuardsState previous, GuardsState current) {
  if (previous.runtimeType != current.runtimeType) {
    return true;
  }
  if (previous is GuardsLoaded && current is GuardsLoaded) {
    if (previous.isLoadingMore != current.isLoadingMore ||
        previous.isRefreshing != current.isRefreshing ||
        previous.hasMore != current.hasMore ||
        previous.searchQuery != current.searchQuery ||
        previous.employees.length != current.employees.length) {
      return true;
    }
    for (var i = 0; i < previous.employees.length; i++) {
      final prev = previous.employees[i];
      final next = current.employees[i];
      if (prev.id != next.id ||
          prev.attendanceStatus != next.attendanceStatus ||
          prev.hasAttendanceRecord != next.hasAttendanceRecord ||
          prev.hasOvertime != next.hasOvertime ||
          prev.todayShift != next.todayShift) {
        return true;
      }
    }
    return false;
  }
  return true;
}
