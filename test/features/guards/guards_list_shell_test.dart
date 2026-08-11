import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_state.dart';
import 'package:adithya_security_services/features/guards/presentation/utils/guards_list_shell.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/personnel_filter_bar.dart';
import 'package:flutter_test/flutter_test.dart';

GuardEmployee _employee({
  required int id,
  GuardAttendanceStatus status = GuardAttendanceStatus.unmarked,
  bool hasAttendanceRecord = false,
  double? overtimeHours,
  GuardAttendanceShift? todayShift,
}) {
  return GuardEmployee(
    id: id,
    name: 'Guard $id',
    attendanceStatus: status,
    hasAttendanceRecord: hasAttendanceRecord,
    hasOvertimeRecord: (overtimeHours ?? 0) > 0,
    overtimeHours: overtimeHours,
    todayShift: todayShift,
  );
}

GuardsLoaded _loaded(List<GuardEmployee> employees) {
  return GuardsLoaded(
    employees: employees,
    currentPage: 1,
    hasMore: false,
    searchQuery: '',
  );
}

void main() {
  group('filteredGuardIds', () {
    final employees = [
      _employee(id: 1, status: GuardAttendanceStatus.present),
      _employee(id: 2, status: GuardAttendanceStatus.absent),
      _employee(id: 3, status: GuardAttendanceStatus.unmarked),
    ];

    test('all returns every id', () {
      expect(filteredGuardIds(employees, PersonnelFilter.all), [1, 2, 3]);
    });

    test('present returns only present', () {
      expect(filteredGuardIds(employees, PersonnelFilter.present), [1]);
    });

    test('absent returns only absent', () {
      expect(filteredGuardIds(employees, PersonnelFilter.absent), [2]);
    });
  });

  group('guardsListShellChanged', () {
    test('returns true when attendance status changes', () {
      final previous = _loaded([
        _employee(id: 1, status: GuardAttendanceStatus.unmarked),
      ]);
      final current = _loaded([
        _employee(
          id: 1,
          status: GuardAttendanceStatus.present,
          hasAttendanceRecord: true,
          todayShift: GuardAttendanceShift.day,
        ),
      ]);

      expect(guardsListShellChanged(previous, current), isTrue);
    });

    test('returns true when switching present to absent', () {
      final previous = _loaded([
        _employee(
          id: 1,
          status: GuardAttendanceStatus.present,
          hasAttendanceRecord: true,
          todayShift: GuardAttendanceShift.day,
        ),
      ]);
      final current = _loaded([
        _employee(
          id: 1,
          status: GuardAttendanceStatus.absent,
          hasAttendanceRecord: true,
        ),
      ]);

      expect(guardsListShellChanged(previous, current), isTrue);
    });

    test('returns false when only loading flags for a card change', () {
      final employees = [
        _employee(id: 1, status: GuardAttendanceStatus.present),
      ];
      final previous = _loaded(employees);
      final current = previous.copyWith(
        attendanceLoadingIds: {1},
      );

      expect(guardsListShellChanged(previous, current), isFalse);
    });

    test('returns true when employee count changes', () {
      final previous = _loaded([_employee(id: 1)]);
      final current = _loaded([_employee(id: 1), _employee(id: 2)]);

      expect(guardsListShellChanged(previous, current), isTrue);
    });
  });
}
