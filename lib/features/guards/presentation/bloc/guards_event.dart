import 'package:adithya_security_services/core/utils/decimal_hours_duration.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:equatable/equatable.dart';

sealed class GuardsEvent extends Equatable {
  const GuardsEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardsListRequested extends GuardsEvent {
  const GuardsListRequested({this.search});

  final String? search;

  @override
  List<Object?> get props => [search];
}

final class GuardsListRefreshed extends GuardsEvent {
  const GuardsListRefreshed({this.search});

  final String? search;

  @override
  List<Object?> get props => [search];
}

final class GuardsSearchChanged extends GuardsEvent {
  const GuardsSearchChanged(this.search);

  final String search;

  @override
  List<Object?> get props => [search];
}

final class GuardsListLoadMoreRequested extends GuardsEvent {
  const GuardsListLoadMoreRequested();
}

/// Marks today's attendance with an optional present [shift].
final class GuardsAttendanceMarked extends GuardsEvent {
  const GuardsAttendanceMarked({
    required this.employeeId,
    required this.status,
    this.shift,
  });

  final int employeeId;
  final GuardAttendanceStatus status;
  final GuardAttendanceShift? shift;

  @override
  List<Object?> get props => [employeeId, status, shift];
}

final class GuardsOvertimeSubmitted extends GuardsEvent {
  const GuardsOvertimeSubmitted({
    required this.employeeId,
    required this.hours,
  });

  final int employeeId;
  final double hours;

  @override
  List<Object?> get props => [employeeId, hours];
}

final class GuardsCardMessageCleared extends GuardsEvent {
  const GuardsCardMessageCleared(this.employeeId);

  final int employeeId;

  @override
  List<Object?> get props => [employeeId];
}

/// Snapshot used by [BlocSelector] to rebuild a single personnel card.
final class GuardCardViewData extends Equatable {
  const GuardCardViewData({
    required this.employee,
    required this.todayAttendanceStatus,
    required this.isAttendanceLoading,
    required this.isOvertimeLoading,
    required this.isTodayAttendanceLocked,
    this.todayShift,
    this.todayExtraHours,
    this.errorMessage,
  });

  final GuardEmployee employee;

  /// Today's attendance status derived by the bloc/domain (not parsed in UI).
  final GuardAttendanceStatus todayAttendanceStatus;

  /// Today's present shift; `null` when absent / unmarked.
  final GuardAttendanceShift? todayShift;

  /// Today's `extra_hours` from attendance; `null` when absent.
  final double? todayExtraHours;

  final bool isAttendanceLoading;
  final bool isOvertimeLoading;

  /// Whether today's attendance already exists and must not be changed.
  final bool isTodayAttendanceLocked;
  final String? errorMessage;

  /// Hours part for the Extra Hours editor; `null` when no today value.
  String? get todayExtraHoursHoursLabel {
    final parts = todayExtraHoursParts;
    return parts?.$1.toString();
  }

  /// Minutes part for the Extra Hours editor; `null` when no today value.
  String? get todayExtraHoursMinutesLabel {
    final parts = todayExtraHoursParts;
    return parts?.$2.toString();
  }

  (int, int)? get todayExtraHoursParts {
    final value = todayExtraHours;
    if (value == null) {
      return null;
    }
    return DecimalHoursDuration.toParts(value);
  }

  @override
  List<Object?> get props => [
        employee,
        todayAttendanceStatus,
        todayShift,
        todayExtraHours,
        isAttendanceLoading,
        isOvertimeLoading,
        isTodayAttendanceLocked,
        errorMessage,
      ];
}
