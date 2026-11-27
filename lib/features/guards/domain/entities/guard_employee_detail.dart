import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:equatable/equatable.dart';

/// Full employee profile from `GET /employees/{id}`.
final class GuardEmployeeDetail extends Equatable {
  const GuardEmployeeDetail({
    required this.id,
    required this.name,
    required this.mobile,
    required this.companyId,
    required this.companyName,
    required this.dailySalary,
    required this.attendance,
    this.photoUrl,
    this.address,
  });

  final int id;
  final String name;
  final String mobile;
  final int companyId;
  final String companyName;
  final double dailySalary;
  final String? photoUrl;
  final String? address;
  final List<GuardAttendanceRecord> attendance;

  int get presentDays => attendance
      .where((day) => day.status == GuardAttendanceDayStatus.present)
      .length;

  int get absentDays => attendance
      .where((day) => day.status == GuardAttendanceDayStatus.absent)
      .length;

  double get attendanceRatePercent {
    final total = attendance.length;
    if (total == 0) {
      return 0;
    }
    return (presentDays / total) * 100;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        mobile,
        companyId,
        companyName,
        dailySalary,
        photoUrl,
        address,
        attendance,
      ];
}
