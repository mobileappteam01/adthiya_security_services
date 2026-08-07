import 'package:equatable/equatable.dart';

/// Agent summary embedded in the dashboard payload.
final class DashboardAgent extends Equatable {
  const DashboardAgent({
    required this.id,
    required this.name,
    required this.mobile,
    this.email,
  });

  final int id;
  final String name;
  final String mobile;
  final String? email;

  @override
  List<Object?> get props => [id, name, mobile, email];
}

/// Aggregated attendance / overtime stats for today.
final class DashboardStats extends Equatable {
  const DashboardStats({
    required this.totalEmployees,
    required this.presentToday,
    required this.absentToday,
    required this.notMarkedToday,
    required this.extraHoursToday,
    required this.attendanceCoveragePercent,
  });

  final int totalEmployees;
  final int presentToday;
  final int absentToday;
  final int notMarkedToday;
  final double extraHoursToday;
  final double attendanceCoveragePercent;

  @override
  List<Object?> get props => [
        totalEmployees,
        presentToday,
        absentToday,
        notMarkedToday,
        extraHoursToday,
        attendanceCoveragePercent,
      ];
}

/// Per-location attendance breakdown.
final class DashboardLocationSummary extends Equatable {
  const DashboardLocationSummary({
    required this.workLocation,
    required this.totalEmployees,
    required this.present,
    required this.absent,
    required this.notMarked,
  });

  final String workLocation;
  final int totalEmployees;
  final int present;
  final int absent;
  final int notMarked;

  @override
  List<Object?> get props => [
        workLocation,
        totalEmployees,
        present,
        absent,
        notMarked,
      ];
}

enum DashboardEmployeeTodayStatus { present, absent, notMarked }

/// Assigned employee row for today's team list.
final class DashboardEmployeeToday extends Equatable {
  const DashboardEmployeeToday({
    required this.id,
    required this.name,
    required this.todayStatus,
    this.workLocation,
    this.photoUrl,
  });

  final int id;
  final String name;
  final String? workLocation;
  final String? photoUrl;
  final DashboardEmployeeTodayStatus todayStatus;

  @override
  List<Object?> get props => [id, name, workLocation, photoUrl, todayStatus];
}

/// Full dashboard snapshot for the authenticated agent.
final class DashboardSnapshot extends Equatable {
  const DashboardSnapshot({
    required this.date,
    required this.agent,
    required this.stats,
    required this.locationSummary,
    required this.employeesToday,
  });

  final String date;
  final DashboardAgent agent;
  final DashboardStats stats;
  final List<DashboardLocationSummary> locationSummary;
  final List<DashboardEmployeeToday> employeesToday;

  bool get isEmpty =>
      stats.totalEmployees == 0 && employeesToday.isEmpty;

  @override
  List<Object?> get props => [
        date,
        agent,
        stats,
        locationSummary,
        employeesToday,
      ];
}
