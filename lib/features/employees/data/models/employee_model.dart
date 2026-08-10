import 'package:adithya_security_services/features/employees/domain/entities/employee.dart';
import 'package:equatable/equatable.dart';

/// Transport DTO for an assigned employee.
final class EmployeeModel extends Equatable {
  const EmployeeModel({
    required this.id,
    required this.name,
    required this.attendanceStatus,
    this.code,
    this.photoUrl,
    this.workLocation,
    this.shiftLabel,
    this.dailySalary,
    this.overtimeHours,
  });

  factory EmployeeModel.fromJson(
    Map<String, dynamic> json, {
    String? Function(String?)? resolvePhotoUrl,
  }) {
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
      code: _readOptionalString(
        json['code'] ??
            json['employee_code'] ??
            json['employee_id'] ??
            json['guard_id'],
      ),
      photoUrl: resolvedPhoto,
      workLocation: _readOptionalString(
        json['work_location'] ??
            json['location'] ??
            json['site'] ??
            json['assigned_location'],
      ),
      shiftLabel: _readOptionalString(
        json['shift'] ?? json['shift_label'] ?? json['shift_name'],
      ),
      dailySalary: _readOptionalDouble(
        json['daily_salary'] ?? json['salary'] ?? json['wage'],
      ),
      attendanceStatus: _readAttendanceStatus(
        json['attendance_status'] ??
            json['status'] ??
            json['today_status'] ??
            json['attendance'],
      ),
      overtimeHours: _readOptionalDouble(
        json['overtime_hours'] ??
            json['extra_hours'] ??
            json['overtime'] ??
            json['ot_hours'],
      ),
    );
  }

  final int id;
  final String name;
  final String? code;
  final String? photoUrl;
  final String? workLocation;
  final String? shiftLabel;
  final double? dailySalary;
  final EmployeeAttendanceStatus attendanceStatus;
  final double? overtimeHours;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      if (code != null) 'code': code,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (workLocation != null) 'work_location': workLocation,
      if (shiftLabel != null) 'shift': shiftLabel,
      if (dailySalary != null) 'daily_salary': dailySalary,
      'attendance_status': switch (attendanceStatus) {
        EmployeeAttendanceStatus.present => 'present',
        EmployeeAttendanceStatus.absent => 'absent',
        EmployeeAttendanceStatus.unknown => 'unknown',
      },
      if (overtimeHours != null) 'overtime_hours': overtimeHours,
    };
  }

  Employee toEntity() {
    return Employee(
      id: id,
      name: name,
      code: code,
      photoUrl: photoUrl,
      workLocation: workLocation,
      shiftLabel: shiftLabel,
      dailySalary: dailySalary,
      attendanceStatus: attendanceStatus,
      overtimeHours: overtimeHours,
    );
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
      final hours = value['hours'] ?? value['hr'] ?? value['value'];
      return _readOptionalDouble(hours);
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
        code,
        photoUrl,
        workLocation,
        shiftLabel,
        dailySalary,
        attendanceStatus,
        overtimeHours,
      ];
}
