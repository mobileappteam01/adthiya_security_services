import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:equatable/equatable.dart';

/// Attendance signal for an employee on the current / relevant day.
enum EmployeeAttendanceStatus { present, absent, unknown }

/// Assigned security employee visible to the authenticated agent.
final class Employee extends Equatable {
  const Employee({
    required this.id,
    required this.name,
    required this.attendanceStatus,
    this.mobile,
    this.photoUrl,
    this.companyId,
    this.companyName,
    this.dailySalary,
    this.attendance = const [],
  });

  final int id;
  final String name;
  final String? mobile;
  final String? photoUrl;
  final int? companyId;
  final String? companyName;
  final double? dailySalary;
  final EmployeeAttendanceStatus attendanceStatus;
  final List<GuardAttendanceRecord> attendance;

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
