import 'package:adithya_security_services/features/employees/domain/entities/employee.dart';
import 'package:adithya_security_services/features/guards/data/models/attendance_model.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:equatable/equatable.dart';

/// Transport DTO for an assigned employee.
final class EmployeeModel extends Equatable {
  const EmployeeModel({
    required this.id,
    required this.name,
    required this.attendanceStatus,
    required this.attendance,
    this.mobile,
    this.photoUrl,
    this.companyId,
    this.companyName,
    this.dailySalary,
  });

  factory EmployeeModel.fromJson(
    Map<String, dynamic> json, {
    String? Function(String?)? resolvePhotoUrl,
  }) {
    final attendance = _parseAttendance(json['attendance']);
    final todayIso = _todayIsoDate();
    final todayRecord = _findTodayAttendance(attendance, todayIso) ??
        (attendance.isNotEmpty ? attendance.first : null);

    final EmployeeAttendanceStatus attendanceStatus;
    if (todayRecord != null) {
      attendanceStatus =
          todayRecord.status == GuardAttendanceDayStatus.present
              ? EmployeeAttendanceStatus.present
              : EmployeeAttendanceStatus.absent;
    } else if (json['attendance'] is List) {
      attendanceStatus = EmployeeAttendanceStatus.unknown;
    } else {
      attendanceStatus = _readAttendanceStatus(
        json['attendance_status'] ??
            json['status'] ??
            json['today_status'] ??
            json['attendance'],
      );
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

    return EmployeeModel(
      id: _readInt(json['id']),
      name: _readString(
        json['name'] ?? json['full_name'] ?? json['employee_name'],
        field: 'name',
      ),
      mobile: _readOptionalString(json['mobile'] ?? json['phone']),
      photoUrl: resolvedPhoto,
      companyId: _readOptionalInt(json['company_id']),
      companyName: _readOptionalString(json['company_name']),
      dailySalary: _readOptionalDouble(
        json['daily_salary'] ?? json['salary'] ?? json['wage'],
      ),
      attendanceStatus: attendanceStatus,
      attendance: attendance,
    );
  }

  final int id;
  final String name;
  final String? mobile;
  final String? photoUrl;
  final int? companyId;
  final String? companyName;
  final double? dailySalary;
  final EmployeeAttendanceStatus attendanceStatus;
  final List<AttendanceModel> attendance;

  Employee toEntity() {
    return Employee(
      id: id,
      name: name,
      mobile: mobile,
      photoUrl: photoUrl,
      companyId: companyId,
      companyName: companyName,
      dailySalary: dailySalary,
      attendanceStatus: attendanceStatus,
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
    return null;
  }

  static EmployeeAttendanceStatus _readAttendanceStatus(Object? value) {
    if (value is Map) {
      return _readAttendanceStatus(
        value['status'] ?? value['state'] ?? value['value'],
      );
    }
    final raw = value?.toString().trim().toLowerCase();
    return switch (raw) {
      'present' || 'on_duty' || 'active' || 'p' =>
        EmployeeAttendanceStatus.present,
      'absent' || 'off_duty' || 'inactive' || 'a' =>
        EmployeeAttendanceStatus.absent,
      _ => EmployeeAttendanceStatus.unknown,
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        mobile,
        photoUrl,
        companyId,
        companyName,
        dailySalary,
        attendanceStatus,
        attendance,
      ];
}
