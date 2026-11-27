import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:equatable/equatable.dart';

/// Transport DTO for a single attendance entry.
final class AttendanceModel extends Equatable {
  const AttendanceModel({
    required this.date,
    required this.status,
    this.shift,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final raw = (json['status'] ?? '').toString().trim().toLowerCase();
    final status = raw == 'absent'
        ? GuardAttendanceDayStatus.absent
        : GuardAttendanceDayStatus.present;
    return AttendanceModel(
      date: (json['date'] ?? '').toString().trim(),
      status: status,
      shift: status == GuardAttendanceDayStatus.present
          ? _readShift(json['shift'])
          : null,
    );
  }

  final String date;
  final GuardAttendanceDayStatus status;
  final GuardAttendanceShift? shift;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'date': date,
      'status': status == GuardAttendanceDayStatus.absent ? 'absent' : 'present',
      'shift': shift?.apiValue,
    };
  }

  GuardAttendanceRecord toEntity() {
    return GuardAttendanceRecord(
      date: date,
      status: status,
      shift: shift,
    );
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
  List<Object?> get props => [date, status, shift];
}
