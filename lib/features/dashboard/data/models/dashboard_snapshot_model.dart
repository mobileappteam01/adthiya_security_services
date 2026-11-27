import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:equatable/equatable.dart';

final class DashboardSnapshotModel extends Equatable {
  const DashboardSnapshotModel({
    required this.date,
    required this.agent,
    required this.stats,
    required this.companySummary,
    required this.employeesToday,
  });

  factory DashboardSnapshotModel.fromJson(
    Map<String, dynamic> json, {
    required String? Function(String?) resolvePhotoUrl,
  }) {
    final data = json['data'];
    final root = data is Map<String, dynamic>
        ? data
        : (data is Map ? Map<String, dynamic>.from(data) : json);

    final agentRaw = root['agent'];
    if (agentRaw is! Map) {
      throw const FormatException('Dashboard response missing agent');
    }
    final statsRaw = root['stats'];
    if (statsRaw is! Map) {
      throw const FormatException('Dashboard response missing stats');
    }

    return DashboardSnapshotModel(
      date: (root['date'] ?? '').toString(),
      agent: DashboardAgentModel.fromJson(Map<String, dynamic>.from(agentRaw)),
      stats: DashboardStatsModel.fromJson(Map<String, dynamic>.from(statsRaw)),
      companySummary: _parseList(root['company_summary'])
          .map(CompanySummaryModel.fromJson)
          .toList(),
      employeesToday: _parseList(root['employees_today'])
          .map(
            (item) => DashboardEmployeeSummaryModel.fromJson(
              item,
              resolvePhotoUrl: resolvePhotoUrl,
            ),
          )
          .toList(),
    );
  }

  final String date;
  final DashboardAgentModel agent;
  final DashboardStatsModel stats;
  final List<CompanySummaryModel> companySummary;
  final List<DashboardEmployeeSummaryModel> employeesToday;

  DashboardSnapshot toEntity() {
    return DashboardSnapshot(
      date: date,
      agent: agent.toEntity(),
      stats: stats.toEntity(),
      companySummary: companySummary.map((item) => item.toEntity()).toList(),
      employeesToday: employeesToday.map((item) => item.toEntity()).toList(),
    );
  }

  static List<Map<String, dynamic>> _parseList(Object? raw) {
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map(Map<String, dynamic>.from)
        .toList();
  }

  @override
  List<Object?> get props => [
        date,
        agent,
        stats,
        companySummary,
        employeesToday,
      ];
}

final class DashboardAgentModel extends Equatable {
  const DashboardAgentModel({
    required this.id,
    required this.name,
    required this.mobile,
    this.email,
  });

  factory DashboardAgentModel.fromJson(Map<String, dynamic> json) {
    return DashboardAgentModel(
      id: _readInt(json['id']),
      name: (json['name'] ?? '').toString(),
      mobile: (json['mobile'] ?? '').toString(),
      email: _optionalString(json['email']),
    );
  }

  final int id;
  final String name;
  final String mobile;
  final String? email;

  DashboardAgent toEntity() => DashboardAgent(
        id: id,
        name: name,
        mobile: mobile,
        email: email,
      );

  @override
  List<Object?> get props => [id, name, mobile, email];
}

final class DashboardStatsModel extends Equatable {
  const DashboardStatsModel({
    required this.totalEmployees,
    required this.presentToday,
    required this.absentToday,
    required this.notMarkedToday,
    required this.attendanceCoveragePercent,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      totalEmployees: _readInt(json['total_employees']),
      presentToday: _readInt(json['present_today']),
      absentToday: _readInt(json['absent_today']),
      notMarkedToday: _readInt(json['not_marked_today']),
      attendanceCoveragePercent:
          _readDouble(json['attendance_coverage_percent']),
    );
  }

  final int totalEmployees;
  final int presentToday;
  final int absentToday;
  final int notMarkedToday;
  final double attendanceCoveragePercent;

  DashboardStats toEntity() => DashboardStats(
        totalEmployees: totalEmployees,
        presentToday: presentToday,
        absentToday: absentToday,
        notMarkedToday: notMarkedToday,
        attendanceCoveragePercent: attendanceCoveragePercent,
      );

  @override
  List<Object?> get props => [
        totalEmployees,
        presentToday,
        absentToday,
        notMarkedToday,
        attendanceCoveragePercent,
      ];
}

final class CompanySummaryModel extends Equatable {
  const CompanySummaryModel({
    required this.companyId,
    required this.companyName,
    required this.totalEmployees,
    required this.present,
    required this.absent,
    required this.notMarked,
  });

  factory CompanySummaryModel.fromJson(Map<String, dynamic> json) {
    return CompanySummaryModel(
      companyId: _readInt(json['company_id']),
      companyName: (json['company_name'] ?? '').toString(),
      totalEmployees: _readInt(json['total_employees']),
      present: _readInt(json['present']),
      absent: _readInt(json['absent']),
      notMarked: _readInt(json['not_marked']),
    );
  }

  final int companyId;
  final String companyName;
  final int totalEmployees;
  final int present;
  final int absent;
  final int notMarked;

  CompanySummary toEntity() => CompanySummary(
        companyId: companyId,
        companyName: companyName,
        totalEmployees: totalEmployees,
        present: present,
        absent: absent,
        notMarked: notMarked,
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

final class DashboardEmployeeSummaryModel extends Equatable {
  const DashboardEmployeeSummaryModel({
    required this.id,
    required this.name,
    required this.todayStatus,
    this.companyId,
    this.companyName,
    this.photoUrl,
    this.todayShift,
  });

  factory DashboardEmployeeSummaryModel.fromJson(
    Map<String, dynamic> json, {
    required String? Function(String?) resolvePhotoUrl,
  }) {
    return DashboardEmployeeSummaryModel(
      id: _readInt(json['id']),
      name: (json['name'] ?? '').toString(),
      companyId: _readOptionalInt(json['company_id']),
      companyName: _optionalString(json['company_name']),
      photoUrl: resolvePhotoUrl(_optionalString(json['photo_url'])),
      todayStatus: _readStatus(json['today_status']),
      todayShift: _readShift(json['shift']),
    );
  }

  final int id;
  final String name;
  final int? companyId;
  final String? companyName;
  final String? photoUrl;
  final DashboardEmployeeTodayStatus todayStatus;
  final GuardAttendanceShift? todayShift;

  DashboardEmployeeSummary toEntity() => DashboardEmployeeSummary(
        id: id,
        name: name,
        companyId: companyId,
        companyName: companyName,
        photoUrl: photoUrl,
        todayStatus: todayStatus,
        todayShift: todayShift,
      );

  static DashboardEmployeeTodayStatus _readStatus(Object? value) {
    final raw = value?.toString().trim().toLowerCase();
    return switch (raw) {
      'present' => DashboardEmployeeTodayStatus.present,
      'absent' => DashboardEmployeeTodayStatus.absent,
      _ => DashboardEmployeeTodayStatus.notMarked,
    };
  }

  static GuardAttendanceShift? _readShift(Object? value) {
    final raw = value?.toString().trim().toLowerCase();
    return switch (raw) {
      'day' => GuardAttendanceShift.day,
      'night' => GuardAttendanceShift.night,
      'both' => GuardAttendanceShift.both,
      _ => null,
    };
  }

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

int _readInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

int? _readOptionalInt(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value.trim());
  }
  return null;
}

double _readDouble(Object? value) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0;
  }
  return 0;
}

String? _optionalString(Object? value) {
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
