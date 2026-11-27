import 'package:adithya_security_services/features/companies/domain/entities/company_directory_item.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';

/// Groups employees by [GuardEmployee.companyId] (unique key).
///
/// Employees without a [GuardEmployee.companyId] are skipped.
/// [companyName] is display-only; the first non-empty name for an id wins.
List<CompanyDirectoryItem> groupEmployeesByCompany(
  List<GuardEmployee> employees,
) {
  final byId = <int, _MutableCompanyAgg>{};

  for (final employee in employees) {
    final companyId = employee.companyId;
    if (companyId == null) {
      continue;
    }

    final agg = byId.putIfAbsent(
      companyId,
      () => _MutableCompanyAgg(
        companyId: companyId,
        companyName: (employee.companyName?.trim().isNotEmpty ?? false)
            ? employee.companyName!.trim()
            : 'Company $companyId',
      ),
    );

    if ((employee.companyName?.trim().isNotEmpty ?? false) &&
        agg.companyName.startsWith('Company ')) {
      agg.companyName = employee.companyName!.trim();
    }

    agg.guardCount += 1;
    switch (employee.attendanceStatus) {
      case GuardAttendanceStatus.present:
        agg.presentCount += 1;
      case GuardAttendanceStatus.absent:
        agg.absentCount += 1;
      case GuardAttendanceStatus.unmarked:
        agg.notMarkedCount += 1;
    }
  }

  final items = byId.values
      .map(
        (agg) => CompanyDirectoryItem(
          companyId: agg.companyId,
          companyName: agg.companyName,
          guardCount: agg.guardCount,
          presentCount: agg.presentCount,
          absentCount: agg.absentCount,
          notMarkedCount: agg.notMarkedCount,
        ),
      )
      .toList()
    ..sort(
      (a, b) => a.companyName.toLowerCase().compareTo(b.companyName.toLowerCase()),
    );

  return items;
}

/// Employees belonging to [companyId] only.
List<GuardEmployee> filterEmployeesByCompanyId(
  List<GuardEmployee> employees,
  int companyId,
) {
  return employees
      .where((employee) => employee.companyId == companyId)
      .toList();
}

class _MutableCompanyAgg {
  _MutableCompanyAgg({
    required this.companyId,
    required this.companyName,
  });

  final int companyId;
  String companyName;
  int guardCount = 0;
  int presentCount = 0;
  int absentCount = 0;
  int notMarkedCount = 0;
}
