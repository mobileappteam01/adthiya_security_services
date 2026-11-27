import 'package:adithya_security_services/core/error/failures/network_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/companies/domain/usecases/get_company_directory_use_case.dart';
import 'package:adithya_security_services/features/companies/presentation/bloc/company_list_bloc.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guards_page_result.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/get_guards_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeGuardsRepository repository;
  late CompanyListBloc bloc;

  setUp(() {
    repository = _FakeGuardsRepository();
    bloc = CompanyListBloc(
      GetCompanyDirectoryUseCase(GetGuardsUseCase(repository)),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('loads companies grouped from employees API', () async {
    repository.pages = [
      GuardsPageResult(
        employees: [
          _employee(1, 7, 'Acme'),
          _employee(2, 7, 'Acme'),
          _employee(3, 8, 'North'),
        ],
        currentPage: 1,
        lastPage: 1,
        perPage: 50,
        total: 3,
      ),
    ];

    expectLater(
      bloc.stream,
      emitsInOrder([
        const CompanyListLoading(),
        isA<CompanyListLoaded>().having(
          (s) => s.companies.map((c) => c.companyId).toSet(),
          'ids',
          {7, 8},
        ),
      ]),
    );

    bloc.add(const CompanyListRequested());
  });

  test('emits empty when no employees', () async {
    repository.pages = [
      const GuardsPageResult(
        employees: [],
        currentPage: 1,
        lastPage: 1,
        perPage: 50,
        total: 0,
      ),
    ];

    expectLater(
      bloc.stream,
      emitsInOrder([
        const CompanyListLoading(),
        const CompanyListEmpty(),
      ]),
    );

    bloc.add(const CompanyListRequested());
  });

  test('emits failure when employees API fails', () async {
    repository.fail = true;

    expectLater(
      bloc.stream,
      emitsInOrder([
        const CompanyListLoading(),
        isA<CompanyListFailure>(),
      ]),
    );

    bloc.add(const CompanyListRequested());
  });

  test('refresh reloads company directory', () async {
    repository.pages = [
      GuardsPageResult(
        employees: [_employee(1, 7, 'Acme')],
        currentPage: 1,
        lastPage: 1,
        perPage: 50,
        total: 1,
      ),
    ];
    bloc.add(const CompanyListRequested());
    await expectLater(bloc.stream, emitsThrough(isA<CompanyListLoaded>()));

    repository.pages = [
      GuardsPageResult(
        employees: [
          _employee(1, 7, 'Acme'),
          _employee(2, 9, 'New Co'),
        ],
        currentPage: 1,
        lastPage: 1,
        perPage: 50,
        total: 2,
      ),
    ];

    expectLater(
      bloc.stream,
      emitsInOrder([
        isA<CompanyListLoaded>().having((s) => s.isRefreshing, 'r', true),
        isA<CompanyListLoaded>().having((s) => s.companies.length, 'len', 2),
      ]),
    );
    bloc.add(const CompanyListRefreshed());
  });
}

GuardEmployee _employee(int id, int companyId, String name) {
  return GuardEmployee(
    id: id,
    name: 'G$id',
    attendanceStatus: GuardAttendanceStatus.unmarked,
    hasAttendanceRecord: false,
    companyId: companyId,
    companyName: name,
  );
}

class _FakeGuardsRepository implements GuardsRepository {
  List<GuardsPageResult> pages = const [];
  bool fail = false;

  @override
  Future<Result<GuardsPageResult>> getEmployees({
    required int page,
    required int perPage,
    String? search,
  }) async {
    if (fail) {
      return const FailureResult(
        NetworkFailure(message: 'Network error', code: 'network'),
      );
    }
    if (pages.isEmpty) {
      return const Success(
        GuardsPageResult(
          employees: [],
          currentPage: 1,
          lastPage: 1,
          perPage: 50,
          total: 0,
        ),
      );
    }
    final index = (page - 1).clamp(0, pages.length - 1);
    return Success(pages[index]);
  }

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
