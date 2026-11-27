import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/companies/domain/entities/company_directory_item.dart';
import 'package:adithya_security_services/features/companies/domain/utils/group_employees_by_company.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/get_guards_use_case.dart';

/// Loads assigned employees via existing API and groups them by companyId.
class GetCompanyDirectoryUseCase {
  GetCompanyDirectoryUseCase(this._getGuardsUseCase);

  final GetGuardsUseCase _getGuardsUseCase;

  static const int _pageSize = 50;
  static const int _maxPages = 40;

  Future<Result<List<CompanyDirectoryItem>>> execute() async {
    final employeesResult = await _loadAllEmployees();
    return switch (employeesResult) {
      FailureResult(:final failure) => FailureResult(failure),
      Success(:final data) => Success(groupEmployeesByCompany(data)),
    };
  }

  Future<Result<List<GuardEmployee>>> loadAllEmployees({
    String? search,
  }) async {
    return _loadAllEmployees(search: search);
  }

  Future<Result<List<GuardEmployee>>> _loadAllEmployees({
    String? search,
  }) async {
    final all = <GuardEmployee>[];
    var page = 1;
    var hasMore = true;

    while (hasMore && page <= _maxPages) {
      final result = await _getGuardsUseCase.execute(
        page: page,
        perPage: _pageSize,
        search: search,
      );

      switch (result) {
        case FailureResult(:final failure):
          return FailureResult(failure);
        case Success(:final data):
          all.addAll(data.employees);
          hasMore = data.hasMore;
          page += 1;
      }
    }

    return Success(all);
  }
}
