import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:equatable/equatable.dart';

/// Attendance status for a guard on the relevant day (typically today).
enum GuardAttendanceStatus { present, absent, unmarked }

/// Assigned security employee shown on the Guards directory.
final class GuardEmployee extends Equatable {
  const GuardEmployee({
    required this.id,
    required this.name,
    required this.attendanceStatus,
    required this.hasAttendanceRecord,
    this.code,
    this.mobile,
    this.photoUrl,
    this.companyId,
    this.companyName,
    this.shiftLabel,
    this.todayShift,
    this.dailySalary,
    this.attendance = const [],
  });

  final int id;
  final String name;
  final String? code;
  final String? mobile;
  final String? photoUrl;
  final int? companyId;
  final String? companyName;
  final String? shiftLabel;
  final double? dailySalary;
  final GuardAttendanceStatus attendanceStatus;

  /// Today's attendance shift when status is present; otherwise `null`.
  final GuardAttendanceShift? todayShift;

  /// `true` when today's attendance already exists (selector locked).
  final bool hasAttendanceRecord;

  /// Full attendance history from the API (newest-first when provided).
  final List<GuardAttendanceRecord> attendance;

  String get displayId => code ?? id.toString();

  /// Whether today's attendance is locked and must not be re-submitted.
  bool get isTodayAttendanceLocked => hasAttendanceRecord;

  GuardEmployee copyWith({
    int? id,
    String? name,
    String? code,
    String? mobile,
    String? photoUrl,
    int? companyId,
    String? companyName,
    String? shiftLabel,
    double? dailySalary,
    GuardAttendanceStatus? attendanceStatus,
    GuardAttendanceShift? todayShift,
    bool clearTodayShift = false,
    bool? hasAttendanceRecord,
    List<GuardAttendanceRecord>? attendance,
  }) {
    return GuardEmployee(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      mobile: mobile ?? this.mobile,
      photoUrl: photoUrl ?? this.photoUrl,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      shiftLabel: shiftLabel ?? this.shiftLabel,
      dailySalary: dailySalary ?? this.dailySalary,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
      todayShift: clearTodayShift ? null : (todayShift ?? this.todayShift),
      hasAttendanceRecord: hasAttendanceRecord ?? this.hasAttendanceRecord,
      attendance: attendance ?? this.attendance,
    );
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
