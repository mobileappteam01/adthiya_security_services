import 'package:adithya_security_services/features/companies/domain/utils/group_employees_by_company.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:flutter_test/flutter_test.dart';

GuardEmployee _employee({
  required int id,
  required int? companyId,
  String? companyName,
  GuardAttendanceStatus status = GuardAttendanceStatus.unmarked,
}) {
  return GuardEmployee(
    id: id,
    name: 'Guard $id',
    attendanceStatus: status,
    hasAttendanceRecord: status != GuardAttendanceStatus.unmarked,
    companyId: companyId,
    companyName: companyName,
  );
}

void main() {
  group('groupEmployeesByCompany', () {
    test('groups uniquely by companyId not companyName', () {
      final items = groupEmployeesByCompany([
        _employee(id: 1, companyId: 7, companyName: 'Acme'),
        _employee(id: 2, companyId: 7, companyName: 'Acme Renamed'),
        _employee(id: 3, companyId: 8, companyName: 'Acme'),
      ]);

      expect(items, hasLength(2));
      expect(items.map((c) => c.companyId).toSet(), {7, 8});
      final acme = items.firstWhere((c) => c.companyId == 7);
      expect(acme.guardCount, 2);
      final other = items.firstWhere((c) => c.companyId == 8);
      expect(other.guardCount, 1);
      expect(other.companyName, 'Acme');
    });

    test('counts present/absent/not marked', () {
      final items = groupEmployeesByCompany([
        _employee(
          id: 1,
          companyId: 1,
          companyName: 'One',
          status: GuardAttendanceStatus.present,
        ),
        _employee(
          id: 2,
          companyId: 1,
          companyName: 'One',
          status: GuardAttendanceStatus.absent,
        ),
        _employee(
          id: 3,
          companyId: 1,
          companyName: 'One',
          status: GuardAttendanceStatus.unmarked,
        ),
      ]);

      expect(items.single.guardCount, 3);
      expect(items.single.presentCount, 1);
      expect(items.single.absentCount, 1);
      expect(items.single.notMarkedCount, 1);
    });

    test('supports single-employee company', () {
      final items = groupEmployeesByCompany([
        _employee(id: 9, companyId: 3, companyName: 'Solo Co'),
      ]);
      expect(items.single.companyId, 3);
      expect(items.single.guardCount, 1);
    });

    test('empty employee list yields empty companies', () {
      expect(groupEmployeesByCompany(const []), isEmpty);
    });

    test('skips employees without companyId', () {
      final items = groupEmployeesByCompany([
        _employee(id: 1, companyId: null, companyName: 'Missing'),
        _employee(id: 2, companyId: 5, companyName: 'Valid'),
      ]);
      expect(items, hasLength(1));
      expect(items.single.companyId, 5);
    });
  });

  group('filterEmployeesByCompanyId', () {
    test('returns only matching company employees', () {
      final employees = [
        _employee(id: 1, companyId: 7, companyName: 'A'),
        _employee(id: 2, companyId: 8, companyName: 'B'),
        _employee(id: 3, companyId: 7, companyName: 'A'),
      ];

      final filtered = filterEmployeesByCompanyId(employees, 7);
      expect(filtered.map((e) => e.id), [1, 3]);
      expect(filtered.every((e) => e.companyId == 7), isTrue);
    });

    test('never includes another company', () {
      final filtered = filterEmployeesByCompanyId(
        [
          _employee(id: 1, companyId: 1, companyName: 'A'),
          _employee(id: 2, companyId: 2, companyName: 'B'),
        ],
        1,
      );
      expect(filtered.map((e) => e.companyId), everyElement(1));
      expect(filtered.any((e) => e.id == 2), isFalse);
    });
  });
}
