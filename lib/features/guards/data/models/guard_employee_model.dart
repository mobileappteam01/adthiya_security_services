import 'package:adithya_security_services/features/guards/data/models/attendance_model.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:equatable/equatable.dart';

/// Transport DTO for a directory employee / guard.
final class GuardEmployeeModel extends Equatable {
  const GuardEmployeeModel({
    required this.id,
    required this.name,
    required this.attendanceStatus,
    required this.hasAttendanceRecord,
    required this.hasOvertimeRecord,
    required this.attendance,
    this.code,
    this.mobile,
    this.photoUrl,
    this.workLocation,
    this.shiftLabel,
    this.todayShift,
    this.dailySalary,
    this.extraHourRate,
    this.overtimeHours,
  });

  factory GuardEmployeeModel.fromJson(
    Map<String, dynamic> json, {
    String? Function(String?)? resolvePhotoUrl,
  }) {
    final attendance = _parseAttendance(json['attendance']);
    final todayIso = _todayIsoDate();
    // List endpoint returns today's attendance only; fall back to first row.
    final todayRecord = _findTodayAttendance(attendance, todayIso) ??
        (attendance.isNotEmpty ? attendance.first : null);

    final legacyStatus = _readAttendanceStatus(
      json['attendance_status'] ?? json['status'] ?? json['today_status'],
    );

    final GuardAttendanceStatus attendanceStatus;
    final bool hasAttendanceRecord;

    if (todayRecord != null) {
      attendanceStatus = todayRecord.status == GuardAttendanceDayStatus.present
          ? GuardAttendanceStatus.present
          : GuardAttendanceStatus.absent;
      hasAttendanceRecord = true;
    } else if (json['attendance'] is List) {
      // Explicit empty / no-today history from the new API.
      attendanceStatus = GuardAttendanceStatus.unmarked;
      hasAttendanceRecord = false;
    } else {
      attendanceStatus = legacyStatus;
      hasAttendanceRecord = legacyStatus != GuardAttendanceStatus.unmarked;
    }

    final legacyOvertimeHours = _readOptionalDouble(
      json['overtime_hours'] ??
          json['extra_hours'] ??
          json['overtime'] ??
          json['ot_hours'],
    );
    final hasOvertimeFlag = _readOptionalBool(
      json['has_overtime'] ??
          json['overtime_recorded'] ??
          json['has_overtime_record'],
    );

    // Prefer today's attendance.extra_hours when present.
    // API often returns extra_hours: 0 with no overtime_entries row — that is
    // NOT an overtime record (PUT /overtime/{date} would 404).
    final todayExtraHours = todayRecord?.extraHours;
    final overtimeHours = todayExtraHours ?? legacyOvertimeHours;
    final hasOvertimeRecord = todayRecord != null
        ? (todayExtraHours != null && todayExtraHours > 0)
        : (hasOvertimeFlag ??
            (overtimeHours != null && overtimeHours > 0));

    final rawPhoto = _readOptionalString(
      json['photo_url'] ??
          json['photo'] ??
          json['avatar'] ??
          json['avatar_url'] ??
          json['image'],
    );
    final resolvedPhoto =
        resolvePhotoUrl != null ? resolvePhotoUrl(rawPhoto) : rawPhoto;

    return GuardEmployeeModel(
      id: _readInt(json['id']),
      name: _readString(
        json['name'] ?? json['full_name'] ?? json['employee_name'],
        field: 'name',
      ),
      code: _readOptionalString(
        json['code'] ??
            json['employee_code'] ??
            json['employee_id'] ??
            json['guard_id'],
      ),
      mobile: _readOptionalString(json['mobile'] ?? json['phone']),
      photoUrl: resolvedPhoto,
      workLocation: _readOptionalString(
        json['work_location'] ??
            json['location'] ??
            json['site'] ??
            json['assigned_location'],
      ),
      shiftLabel: _readOptionalString(
        json['shift_label'] ?? json['shift_name'],
      ),
      todayShift: todayRecord?.status == GuardAttendanceDayStatus.present
          ? todayRecord?.shift
          : null,
      dailySalary: _readOptionalDouble(
        json['daily_salary'] ?? json['salary'] ?? json['wage'],
      ),
      extraHourRate: _readOptionalDouble(
        json['extra_hour_rate'] ?? json['overtime_rate'],
      ),
      attendanceStatus: attendanceStatus,
      hasAttendanceRecord: hasAttendanceRecord,
      overtimeHours: overtimeHours,
      hasOvertimeRecord: hasOvertimeRecord,
      attendance: attendance,
    );
  }

  final int id;
  final String name;
  final String? code;
  final String? mobile;
  final String? photoUrl;
  final String? workLocation;
  final String? shiftLabel;
  final GuardAttendanceShift? todayShift;
  final double? dailySalary;
  final double? extraHourRate;
  final GuardAttendanceStatus attendanceStatus;
  final bool hasAttendanceRecord;
  final double? overtimeHours;
  final bool hasOvertimeRecord;
  final List<AttendanceModel> attendance;

  GuardEmployee toEntity() {
    return GuardEmployee(
      id: id,
      name: name,
      code: code,
      mobile: mobile,
      photoUrl: photoUrl,
      workLocation: workLocation,
      shiftLabel: shiftLabel,
      todayShift: todayShift,
      dailySalary: dailySalary,
      extraHourRate: extraHourRate,
      attendanceStatus: attendanceStatus,
      hasAttendanceRecord: hasAttendanceRecord,
      overtimeHours: overtimeHours,
      hasOvertimeRecord: hasOvertimeRecord,
      attendance: attendance.map((item) => item.toEntity()).toList(),
    );
  }

  static List<AttendanceModel> _parseAttendance(Object? raw) {
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((item) => AttendanceModel.fromJson(Map<String, dynamic>.from(item)))
        .where((item) => item.date.isNotEmpty)
        .toList();
  }

  static AttendanceModel? _findTodayAttendance(
    List<AttendanceModel> attendance,
    String todayIso,
  ) {
    for (final item in attendance) {
      if (item.date == todayIso) {
        return item;
      }
    }
    return null;
  }

  static String _todayIsoDate() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  static int _readInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.parse(value);
    }
    throw FormatException('Expected int for employee id, got: $value');
  }

  static String _readString(Object? value, {required String field}) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw FormatException('Expected non-empty String for $field, got: $value');
  }

  static String? _readOptionalString(Object? value) {
    if (value == null) {
      return null;
    }
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double? _readOptionalDouble(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    if (value is Map) {
      return _readOptionalDouble(
        value['hours'] ?? value['hr'] ?? value['value'],
      );
    }
    return null;
  }

  static bool? _readOptionalBool(Object? value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == '0') {
        return false;
      }
    }
    return null;
  }

  static GuardAttendanceStatus _readAttendanceStatus(Object? value) {
    if (value is Map) {
      return _readAttendanceStatus(
        value['status'] ?? value['state'] ?? value['value'],
      );
    }
    final raw = value?.toString().trim().toLowerCase();
    return switch (raw) {
      'present' || 'on_duty' || 'active' || 'p' =>
        GuardAttendanceStatus.present,
      'absent' || 'off_duty' || 'inactive' || 'a' =>
        GuardAttendanceStatus.absent,
      _ => GuardAttendanceStatus.unmarked,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        mobile,
        photoUrl,
        workLocation,
        shiftLabel,
        todayShift,
        dailySalary,
        extraHourRate,
        attendanceStatus,
        hasAttendanceRecord,
        overtimeHours,
        hasOvertimeRecord,
        attendance,
      ];
}
