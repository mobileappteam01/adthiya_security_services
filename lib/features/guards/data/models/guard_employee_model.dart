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
    required this.attendance,
    this.code,
    this.mobile,
    this.photoUrl,
    this.companyId,
    this.companyName,
    this.shiftLabel,
    this.todayShift,
    this.dailySalary,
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
      attendanceStatus = GuardAttendanceStatus.unmarked;
      hasAttendanceRecord = false;
    } else {
      attendanceStatus = legacyStatus;
      hasAttendanceRecord = legacyStatus != GuardAttendanceStatus.unmarked;
    }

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
      companyId: _readOptionalInt(json['company_id']),
      companyName: _readOptionalString(json['company_name']),
      shiftLabel: _readOptionalString(
        json['shift_label'] ?? json['shift_name'],
      ),
      todayShift: todayRecord?.status == GuardAttendanceDayStatus.present
          ? todayRecord?.shift
          : null,
      dailySalary: _readOptionalDouble(
        json['daily_salary'] ?? json['salary'] ?? json['wage'],
      ),
      attendanceStatus: attendanceStatus,
      hasAttendanceRecord: hasAttendanceRecord,
      attendance: attendance,
    );
  }

  final int id;
  final String name;
  final String? code;
  final String? mobile;
  final String? photoUrl;
  final int? companyId;
  final String? companyName;
  final String? shiftLabel;
  final GuardAttendanceShift? todayShift;
  final double? dailySalary;
  final GuardAttendanceStatus attendanceStatus;
  final bool hasAttendanceRecord;
  final List<AttendanceModel> attendance;

  GuardEmployee toEntity() {
    return GuardEmployee(
      id: id,
      name: name,
      code: code,
      mobile: mobile,
      photoUrl: photoUrl,
      companyId: companyId,
      companyName: companyName,
      shiftLabel: shiftLabel,
      todayShift: todayShift,
      dailySalary: dailySalary,
      attendanceStatus: attendanceStatus,
      hasAttendanceRecord: hasAttendanceRecord,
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

  static int? _readOptionalInt(Object? value) {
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
        companyId,
        companyName,
        shiftLabel,
        todayShift,
        dailySalary,
        attendanceStatus,
        hasAttendanceRecord,
        attendance,
      ];
}
