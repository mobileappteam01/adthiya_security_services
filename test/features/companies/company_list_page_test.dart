import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/config/app_flavor.dart';
import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_theme.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/companies/domain/usecases/get_company_directory_use_case.dart';
import 'package:adithya_security_services/features/companies/presentation/bloc/company_list_bloc.dart';
import 'package:adithya_security_services/features/companies/presentation/pages/company_list_page.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guards_page_result.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/get_guards_use_case.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppEnvironment.resetForTest();
    AppEnvironment.initialize(flavor: AppFlavor.development);
  });

  tearDown(AppEnvironment.resetForTest);

  testWidgets('company selection passes companyId', (tester) async {
    final repository = _FakeGuardsRepository()
      ..pages = [
        GuardsPageResult(
          employees: [
            GuardEmployee(
              id: 1,
              name: 'A',
              attendanceStatus: GuardAttendanceStatus.unmarked,
              hasAttendanceRecord: false,
              companyId: 42,
              companyName: 'Phase Three Co',
            ),
          ],
          currentPage: 1,
          lastPage: 1,
          perPage: 50,
          total: 1,
        ),
      ];

    int? selectedId;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: CompanyListPage(
          companyListBloc: CompanyListBloc(
            GetCompanyDirectoryUseCase(GetGuardsUseCase(repository)),
          ),
          onCompanySelected: (id) => selectedId = id,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Companies'), findsOneWidget);
    expect(find.text('Phase Three Co'), findsOneWidget);

    await tester.tap(find.text('Phase Three Co'));
    await tester.pump();
    expect(selectedId, 42);
  });

  test('companyGuardsPath preserves companyId', () {
    expect(
      AppRoutes.companyGuardsPath(17),
      '/companies/17/guards',
    );
    expect(
      AppRoutes.companyGuardsPath(17, companyName: 'Acme'),
      '/companies/17/guards?name=Acme',
    );
  });
}

class _FakeGuardsRepository implements GuardsRepository {
  List<GuardsPageResult> pages = const [];

  @override
  Future<Result<GuardsPageResult>> getEmployees({
    required int page,
    required int perPage,
    String? search,
  }) async =>
      Success(pages.first);

  @override
  Future<Result<GuardEmployeeDetail>> getEmployeeDetail(int employeeId) {
    throw UnimplementedError();
  }

  @override
  Future<Result<GuardEmployee>> setAttendance({
    required GuardEmployee employee,
    required GuardAttendanceStatus status,
    required String date,
    GuardAttendanceShift? shift,
  }) {
    throw UnimplementedError();
  }
}
