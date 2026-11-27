import 'package:equatable/equatable.dart';

enum GuardAttendanceDayStatus { present, absent }

/// Work shift required when marking an employee Present.
enum GuardAttendanceShift { day, night, both }

/// A single attendance day for an employee.
final class GuardAttendanceRecord extends Equatable {
  const GuardAttendanceRecord({
    required this.date,
    required this.status,
    this.shift,
  });

  /// ISO date `yyyy-MM-dd`.
  final String date;
  final GuardAttendanceDayStatus status;

  /// Present shift (`day` / `night` / `both`); `null` when absent.
  final GuardAttendanceShift? shift;

  GuardAttendanceRecord copyWith({
    String? date,
    GuardAttendanceDayStatus? status,
    GuardAttendanceShift? shift,
    bool clearShift = false,
  }) {
    return GuardAttendanceRecord(
      date: date ?? this.date,
      status: status ?? this.status,
      shift: clearShift ? null : (shift ?? this.shift),
    );
  }

  @override
  List<Object?> get props => [date, status, shift];
}

extension GuardAttendanceShiftX on GuardAttendanceShift {
  String get apiValue => switch (this) {
        GuardAttendanceShift.day => 'day',
        GuardAttendanceShift.night => 'night',
        GuardAttendanceShift.both => 'both',
      };

  String get label => switch (this) {
        GuardAttendanceShift.day => 'Day',
        GuardAttendanceShift.night => 'Night',
        GuardAttendanceShift.both => 'Both',
      };
}
