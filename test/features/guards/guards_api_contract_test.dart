import 'package:adithya_security_services/core/error/failures/unknown_failure.dart';
import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/data/datasources/authentication_remote_datasource_impl.dart';
import 'package:adithya_security_services/features/dashboard/data/datasources/dashboard_remote_datasource_impl.dart';
import 'package:adithya_security_services/features/guards/data/datasources/guards_remote_datasource.dart';
import 'package:adithya_security_services/features/guards/data/datasources/guards_remote_datasource_impl.dart';
import 'package:adithya_security_services/features/guards/data/models/guard_employee_detail_model.dart';
import 'package:adithya_security_services/features/guards/data/models/guard_employee_model.dart';
import 'package:adithya_security_services/features/guards/data/models/guards_list_response_model.dart';
import 'package:adithya_security_services/features/guards/data/repositories/guards_repository_impl.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guards_page_result.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/set_guard_attendance_use_case.dart';
import 'package:adithya_security_services/features/support_tickets/data/datasources/support_tickets_remote_datasource_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Agent API path contract', () {
    test('paths match backend AgentApiTest / API docs (relative to baseUrl)', () {
      expect(AuthenticationApiPaths.login, 'login');
      expect(AuthenticationApiPaths.logout, 'logout');
      expect(DashboardApiPaths.dashboard, 'dashboard');
      expect(GuardsApiPaths.employees, 'employees');
      expect(GuardsApiPaths.employeeDetail(12), 'employees/12');
      expect(GuardsApiPaths.attendance(12), 'employees/12/attendance');
      expect(
        GuardsApiPaths.attendanceForDate(12, '2026-07-27'),
        'employees/12/attendance/2026-07-27',
      );
      expect(SupportTicketsApiPaths.tickets, 'tickets');
      expect(SupportTicketsApiPaths.ticketDetail(3), 'tickets/3');
      expect(SupportTicketsApiPaths.ticketMessages(3), 'tickets/3/messages');
    });
  });

  group('Attendance payload (backend AgentApiTest)', () {
    test('present requires shift in body', () {
      final payload = GuardsRemoteDataSourceImpl.attendancePayload(
        date: '2026-07-27',
        status: GuardAttendanceStatus.present,
        shift: GuardAttendanceShift.day,
      );

      expect(payload, <String, dynamic>{
        'date': '2026-07-27',
        'status': 'present',
        'shift': 'day',
      });
    });

    test('present with both shift succeeds shape', () {
      final payload = GuardsRemoteDataSourceImpl.attendancePayload(
        date: '2026-07-27',
        status: GuardAttendanceStatus.present,
        shift: GuardAttendanceShift.both,
      );

      expect(payload['shift'], 'both');
    });

    test('absent sends shift: null', () {
      final payload = GuardsRemoteDataSourceImpl.attendancePayload(
        date: '2026-07-27',
        status: GuardAttendanceStatus.absent,
      );

      expect(payload, <String, dynamic>{
        'date': '2026-07-27',
        'status': 'absent',
        'shift': null,
      });
    });

    test('update payload omits date', () {
      final payload = GuardsRemoteDataSourceImpl.attendancePayload(
        date: '2026-07-27',
        status: GuardAttendanceStatus.present,
        shift: GuardAttendanceShift.night,
        includeDate: false,
      );

      expect(payload, <String, dynamic>{
        'status': 'present',
        'shift': 'night',
      });
    });

    test('payload never includes overtime or extra_hours', () {
      final present = GuardsRemoteDataSourceImpl.attendancePayload(
        date: '2026-07-27',
        status: GuardAttendanceStatus.present,
        shift: GuardAttendanceShift.day,
      );
      final absent = GuardsRemoteDataSourceImpl.attendancePayload(
        date: '2026-07-27',
        status: GuardAttendanceStatus.absent,
      );

      expect(present.containsKey('hours'), isFalse);
      expect(present.containsKey('extra_hours'), isFalse);
      expect(present.containsKey('overtime'), isFalse);
      expect(absent.containsKey('hours'), isFalse);
      expect(absent.containsKey('extra_hours'), isFalse);
    });
  });

  group('GuardEmployeeModel company + attendance mapping', () {
    test('maps company_id / company_name and ignores extra_hours', () {
      final today = _todayIso();
      final model = GuardEmployeeModel.fromJson(<String, dynamic>{
        'id': 1,
        'name': 'Suresh',
        'mobile': '9000000001',
        'company_id': 7,
        'company_name': 'Acme Security',
        'daily_salary': 500.0,
        'photo_url': '/storage/employees/photos/xxx.jpg',
        'attendance': [
          <String, dynamic>{
            'date': today,
            'status': 'present',
            'shift': 'day',
            'extra_hours': 2.5,
          },
        ],
      });

      expect(model.companyId, 7);
      expect(model.companyName, 'Acme Security');
      expect(model.dailySalary, 500.0);
      expect(model.hasAttendanceRecord, isTrue);
      expect(model.attendanceStatus, GuardAttendanceStatus.present);
      expect(model.todayShift, GuardAttendanceShift.day);
      expect(model.attendance.single.shift, GuardAttendanceShift.day);
    });

    test('absent day has null shift', () {
      final today = _todayIso();
      final model = GuardEmployeeModel.fromJson(<String, dynamic>{
        'id': 1,
        'name': 'Suresh',
        'company_id': 7,
        'company_name': 'Acme Security',
        'attendance': [
          <String, dynamic>{
            'date': today,
            'status': 'absent',
            'shift': null,
          },
        ],
      });

      expect(model.attendanceStatus, GuardAttendanceStatus.absent);
      expect(model.todayShift, isNull);
    });

    test('does not map work_location', () {
      final model = GuardEmployeeModel.fromJson(<String, dynamic>{
        'id': 1,
        'name': 'Suresh',
        'company_id': 3,
        'company_name': 'North Gate Co',
        'work_location': 'Gate A - Tech Park',
        'attendance': <dynamic>[],
      });

      expect(model.companyName, 'North Gate Co');
      expect(model.companyId, 3);
    });
  });

  group('GuardEmployeeDetailModel company mapping', () {
    test('maps company fields instead of work_location', () {
      final model = GuardEmployeeDetailModel.fromJson(
        <String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'id': 12,
            'name': 'Suresh',
            'mobile': '9000000001',
            'company_id': 7,
            'company_name': 'Acme Security',
            'daily_salary': 500.0,
            'photo_url': null,
            'address': 'Bangalore',
            'attendance': <dynamic>[],
          },
        },
        resolvePhotoUrl: (url) => url,
      );

      expect(model.companyId, 7);
      expect(model.companyName, 'Acme Security');
      expect(model.dailySalary, 500.0);
      expect(model.toEntity().companyName, 'Acme Security');
    });
  });

  group('GuardsRepositoryImpl upsert strategy', () {
    late _FakeGuardsRemote remote;
    late GuardsRepositoryImpl repository;

    setUp(() {
      remote = _FakeGuardsRemote();
      repository = GuardsRepositoryImpl(remote, ExceptionMapper());
    });

    test('setAttendance always POSTs even when hasAttendanceRecord is true',
        () async {
      final employee = _employee(
        hasAttendanceRecord: true,
        attendanceStatus: GuardAttendanceStatus.present,
        todayShift: GuardAttendanceShift.day,
      );

      final result = await repository.setAttendance(
        employee: employee,
        status: GuardAttendanceStatus.present,
        shift: GuardAttendanceShift.both,
        date: '2026-07-27',
      );

      expect(result, isA<Success<GuardEmployee>>());
      expect(remote.createAttendanceCalls, 1);
      expect(remote.updateAttendanceCalls, 0);
      expect(remote.lastAttendanceShift, GuardAttendanceShift.both);
    });

    test('setAttendance absent clears shift locally', () async {
      final employee = _employee(hasAttendanceRecord: false);

      final result = await repository.setAttendance(
        employee: employee,
        status: GuardAttendanceStatus.absent,
        date: '2026-07-27',
      );

      final updated = (result as Success<GuardEmployee>).data;
      expect(updated.attendanceStatus, GuardAttendanceStatus.absent);
      expect(updated.todayShift, isNull);
      expect(remote.createAttendanceCalls, 1);
      expect(remote.lastAttendanceShift, isNull);
    });
  });

  group('SetGuardAttendanceUseCase', () {
    late _FakeGuardsRepository repo;
    late SetGuardAttendanceUseCase useCase;

    setUp(() {
      repo = _FakeGuardsRepository();
      useCase = SetGuardAttendanceUseCase(repo);
    });

    test('present without shift fails locally (mirrors backend 422)', () async {
      final result = await useCase.execute(
        employee: _employee(),
        status: GuardAttendanceStatus.present,
      );

      expect(result, isA<FailureResult<GuardEmployee>>());
      final failure = (result as FailureResult<GuardEmployee>).failure;
      expect(failure, isA<UnknownFailure>());
      expect((failure as UnknownFailure).code, 'shift_required');
      expect(repo.setAttendanceCalls, 0);
    });

    test('present with shift calls repository', () async {
      final employee = _employee();
      repo.result = Success(employee);

      final result = await useCase.execute(
        employee: employee,
        status: GuardAttendanceStatus.present,
        shift: GuardAttendanceShift.day,
      );

      expect(result, isA<Success<GuardEmployee>>());
      expect(repo.setAttendanceCalls, 1);
      expect(repo.lastShift, GuardAttendanceShift.day);
    });

    test('absent does not require shift', () async {
      final employee = _employee();
      repo.result = Success(employee);

      final result = await useCase.execute(
        employee: employee,
        status: GuardAttendanceStatus.absent,
      );

      expect(result, isA<Success<GuardEmployee>>());
      expect(repo.setAttendanceCalls, 1);
      expect(repo.lastShift, isNull);
    });
  });
}

String _todayIso() {
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}

GuardEmployee _employee({
  bool hasAttendanceRecord = false,
  GuardAttendanceStatus attendanceStatus = GuardAttendanceStatus.unmarked,
  GuardAttendanceShift? todayShift,
}) {
  return GuardEmployee(
    id: 1,
    name: 'Suresh',
    attendanceStatus: attendanceStatus,
    todayShift: todayShift,
    hasAttendanceRecord: hasAttendanceRecord,
    attendance: const [],
  );
}

class _FakeGuardsRemote implements GuardsRemoteDataSource {
  int createAttendanceCalls = 0;
  int updateAttendanceCalls = 0;
  GuardAttendanceShift? lastAttendanceShift;

  @override
  Future<void> createAttendance({
    required int employeeId,
    required String date,
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
  }) async {
    createAttendanceCalls++;
    lastAttendanceShift = shift;
  }

  @override
  Future<void> updateAttendance({
    required int employeeId,
    required String date,
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
  }) async {
    updateAttendanceCalls++;
  }

  @override
  Future<GuardEmployeeDetailModel> getEmployeeDetail(int employeeId) {
    throw UnimplementedError();
  }

  @override
  Future<GuardsListResponseModel> getEmployees({
    required int page,
    required int perPage,
    String? search,
  }) {
    throw UnimplementedError();
  }
}

class _FakeGuardsRepository implements GuardsRepository {
  int setAttendanceCalls = 0;
  GuardAttendanceShift? lastShift;
  Result<GuardEmployee>? result;

  @override
  Future<Result<GuardEmployee>> setAttendance({
    required GuardEmployee employee,
    required GuardAttendanceStatus status,
    required String date,
    GuardAttendanceShift? shift,
  }) async {
    setAttendanceCalls++;
    lastShift = shift;
    return result ?? Success(employee);
  }

  @override
  Future<Result<GuardEmployeeDetail>> getEmployeeDetail(int employeeId) {
    throw UnimplementedError();
  }

  @override
  Future<Result<GuardsPageResult>> getEmployees({
    required int page,
    required int perPage,
    String? search,
  }) {
    throw UnimplementedError();
  }
}
