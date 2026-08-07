import 'package:equatable/equatable.dart';

/// Attendance signal for an employee on the current / relevant day.
enum EmployeeAttendanceStatus { present, absent, unknown }

/// Assigned security employee visible to the authenticated agent.
final class Employee extends Equatable {
  const Employee({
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

  final int id;
  final String name;
  final String? code;
  final String? photoUrl;
  final String? workLocation;
  final String? shiftLabel;
  final double? dailySalary;
  final EmployeeAttendanceStatus attendanceStatus;
  final double? overtimeHours;

  bool get hasOvertime => (overtimeHours ?? 0) > 0;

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
