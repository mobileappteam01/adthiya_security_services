import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:equatable/equatable.dart';

final class DashboardSnapshotModel extends Equatable {
  const DashboardSnapshotModel({
    required this.date,
    required this.agent,
    required this.stats,
    required this.locationSummary,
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
      locationSummary: _parseList(root['location_summary'])
          .map(DashboardLocationSummaryModel.fromJson)
          .toList(),
      employeesToday: _parseList(root['employees_today'])
          .map(
            (item) => DashboardEmployeeTodayModel.fromJson(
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
  final List<DashboardLocationSummaryModel> locationSummary;
  final List<DashboardEmployeeTodayModel> employeesToday;

  DashboardSnapshot toEntity() {
    return DashboardSnapshot(
      date: date,
      agent: agent.toEntity(),
      stats: stats.toEntity(),
      locationSummary:
          locationSummary.map((item) => item.toEntity()).toList(),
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
        locationSummary,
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
    required this.extraHoursToday,
    required this.attendanceCoveragePercent,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      totalEmployees: _readInt(json['total_employees']),
      presentToday: _readInt(json['present_today']),
      absentToday: _readInt(json['absent_today']),
      notMarkedToday: _readInt(json['not_marked_today']),
      extraHoursToday: _readDouble(json['extra_hours_today']),
      attendanceCoveragePercent:
          _readDouble(json['attendance_coverage_percent']),
    );
  }

  final int totalEmployees;
  final int presentToday;
  final int absentToday;
  final int notMarkedToday;
  final double extraHoursToday;
  final double attendanceCoveragePercent;

  DashboardStats toEntity() => DashboardStats(
        totalEmployees: totalEmployees,
        presentToday: presentToday,
        absentToday: absentToday,
        notMarkedToday: notMarkedToday,
        extraHoursToday: extraHoursToday,
        attendanceCoveragePercent: attendanceCoveragePercent,
      );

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

final class DashboardLocationSummaryModel extends Equatable {
  const DashboardLocationSummaryModel({
    required this.workLocation,
    required this.totalEmployees,
    required this.present,
    required this.absent,
    required this.notMarked,
  });

  factory DashboardLocationSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardLocationSummaryModel(
      workLocation: (json['work_location'] ?? '').toString(),
      totalEmployees: _readInt(json['total_employees']),
      present: _readInt(json['present']),
      absent: _readInt(json['absent']),
      notMarked: _readInt(json['not_marked']),
    );
  }

  final String workLocation;
  final int totalEmployees;
  final int present;
  final int absent;
  final int notMarked;

  DashboardLocationSummary toEntity() => DashboardLocationSummary(
        workLocation: workLocation,
        totalEmployees: totalEmployees,
        present: present,
        absent: absent,
        notMarked: notMarked,
      );

  @override
  List<Object?> get props => [
        workLocation,
        totalEmployees,
        present,
        absent,
        notMarked,
      ];
}

final class DashboardEmployeeTodayModel extends Equatable {
  const DashboardEmployeeTodayModel({
    required this.id,
    required this.name,
    required this.todayStatus,
    this.workLocation,
    this.photoUrl,
  });

  factory DashboardEmployeeTodayModel.fromJson(
    Map<String, dynamic> json, {
    required String? Function(String?) resolvePhotoUrl,
  }) {
    return DashboardEmployeeTodayModel(
      id: _readInt(json['id']),
      name: (json['name'] ?? '').toString(),
      workLocation: _optionalString(json['work_location']),
      photoUrl: resolvePhotoUrl(_optionalString(json['photo_url'])),
      todayStatus: _readStatus(json['today_status']),
    );
  }

  final int id;
  final String name;
  final String? workLocation;
  final String? photoUrl;
  final DashboardEmployeeTodayStatus todayStatus;

  DashboardEmployeeToday toEntity() => DashboardEmployeeToday(
        id: id,
        name: name,
        workLocation: workLocation,
        photoUrl: photoUrl,
        todayStatus: todayStatus,
      );

  static DashboardEmployeeTodayStatus _readStatus(Object? value) {
    final raw = value?.toString().trim().toLowerCase();
    return switch (raw) {
      'present' => DashboardEmployeeTodayStatus.present,
      'absent' => DashboardEmployeeTodayStatus.absent,
      _ => DashboardEmployeeTodayStatus.notMarked,
    };
  }

  @override
  List<Object?> get props => [id, name, workLocation, photoUrl, todayStatus];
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
