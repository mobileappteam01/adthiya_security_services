import 'package:adithya_security_services/features/companies/domain/entities/company.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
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

/// Aggregated attendance stats for today.
final class DashboardStats extends Equatable {
  const DashboardStats({
    required this.totalEmployees,
    required this.presentToday,
    required this.absentToday,
    required this.notMarkedToday,
    required this.attendanceCoveragePercent,
  });

  final int totalEmployees;
  final int presentToday;
  final int absentToday;
  final int notMarkedToday;
  final double attendanceCoveragePercent;

  @override
  List<Object?> get props => [
        totalEmployees,
        presentToday,
        absentToday,
        notMarkedToday,
        attendanceCoveragePercent,
      ];
}

/// Per-company attendance breakdown for the dashboard.
final class CompanySummary extends Equatable {
  const CompanySummary({
    required this.companyId,
    required this.companyName,
    required this.totalEmployees,
    required this.present,
    required this.absent,
    required this.notMarked,
  });

  final int companyId;
  final String companyName;
  final int totalEmployees;
  final int present;
  final int absent;
  final int notMarked;

  Company toCompany() => Company(
        companyId: companyId,
        companyName: companyName,
      );

  @override
  List<Object?> get props => [
        companyId,
        companyName,
        totalEmployees,
        present,
        absent,
        notMarked,
      ];
}

enum DashboardEmployeeTodayStatus { present, absent, notMarked }

/// Assigned employee row for today's team list.
final class DashboardEmployeeSummary extends Equatable {
  const DashboardEmployeeSummary({
    required this.id,
    required this.name,
    required this.todayStatus,
    this.companyId,
    this.companyName,
    this.photoUrl,
    this.todayShift,
  });

  final int id;
  final String name;
  final int? companyId;
  final String? companyName;
  final String? photoUrl;
  final DashboardEmployeeTodayStatus todayStatus;
  final GuardAttendanceShift? todayShift;

  @override
  List<Object?> get props => [
        id,
        name,
        companyId,
        companyName,
        photoUrl,
        todayStatus,
        todayShift,
      ];
}

/// Full dashboard snapshot for the authenticated agent.
final class DashboardSnapshot extends Equatable {
  const DashboardSnapshot({
    required this.date,
    required this.agent,
    required this.stats,
    required this.companySummary,
    required this.employeesToday,
  });

  final String date;
  final DashboardAgent agent;
  final DashboardStats stats;
  final List<CompanySummary> companySummary;
  final List<DashboardEmployeeSummary> employeesToday;

  bool get isEmpty =>
      stats.totalEmployees == 0 &&
      companySummary.isEmpty &&
      employeesToday.isEmpty;

  @override
  List<Object?> get props => [
        date,
        agent,
        stats,
        companySummary,
        employeesToday,
      ];
}
