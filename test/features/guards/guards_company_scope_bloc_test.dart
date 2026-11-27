import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guards_page_result.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/get_guards_use_case.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/set_guard_attendance_use_case.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_bloc.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_event.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeGuardsRepository repository;
  late GuardsBloc bloc;

  setUp(() {
    repository = _FakeGuardsRepository();
    final getGuards = GetGuardsUseCase(repository);
    bloc = GuardsBloc(
      getGuards,
      SetGuardAttendanceUseCase(repository),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('company-scoped list shows only selected company employees', () async {
    repository.pages = [
      GuardsPageResult(
        employees: [
          _employee(1, 7),
          _employee(2, 8),
          _employee(3, 7),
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
        const GuardsLoading(),
        isA<GuardsLoaded>().having(
          (s) => s.employees.map((e) => e.id).toList(),
          'ids',
          [1, 3],
        ),
      ]),
    );

    bloc.add(const GuardsListRequested(companyId: 7));
  });

  test('company-scoped empty company emits empty', () async {
    repository.pages = [
      GuardsPageResult(
        employees: [_employee(1, 8)],
        currentPage: 1,
        lastPage: 1,
        perPage: 50,
        total: 1,
      ),
    ];

    expectLater(
      bloc.stream,
      emitsInOrder([
        const GuardsLoading(),
        isA<GuardsEmpty>(),
      ]),
    );

    bloc.add(const GuardsListRequested(companyId: 7));
  });

  test('attendance mark uses employeeId and updates that employee only',
      () async {
    repository.pages = [
      GuardsPageResult(
        employees: [
          _employee(1, 7),
          _employee(2, 7),
        ],
        currentPage: 1,
        lastPage: 1,
        perPage: 50,
        total: 2,
      ),
    ];

    bloc.add(const GuardsListRequested(companyId: 7));
    await expectLater(bloc.stream, emitsThrough(isA<GuardsLoaded>()));

    expectLater(
      bloc.stream,
      emitsThrough(
        isA<GuardsLoaded>().having(
          (s) => s.employees.firstWhere((e) => e.id == 1).attendanceStatus,
          'status',
          GuardAttendanceStatus.present,
        ),
      ),
    );

    bloc.add(
      const GuardsAttendanceMarked(
        employeeId: 1,
        status: GuardAttendanceStatus.present,
        shift: GuardAttendanceShift.day,
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(repository.lastAttendanceEmployeeId, 1);
  });
}

GuardEmployee _employee(int id, int companyId) {
  return GuardEmployee(
    id: id,
    name: 'G$id',
    attendanceStatus: GuardAttendanceStatus.unmarked,
    hasAttendanceRecord: false,
    companyId: companyId,
    companyName: 'Co $companyId',
  );
}

class _FakeGuardsRepository implements GuardsRepository {
  List<GuardsPageResult> pages = const [];
  int? lastAttendanceEmployeeId;

  @override
  Future<Result<GuardsPageResult>> getEmployees({
    required int page,
    required int perPage,
    String? search,
  }) async {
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
  }) async {
    lastAttendanceEmployeeId = employee.id;
    return Success(
      employee.copyWith(
        attendanceStatus: status,
        todayShift: shift,
        clearTodayShift: status != GuardAttendanceStatus.present,
        hasAttendanceRecord: true,
      ),
    );
  }
}
