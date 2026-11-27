import 'package:adithya_security_services/core/error/failures/network_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:adithya_security_services/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:adithya_security_services/features/dashboard/domain/usecases/get_dashboard_use_case.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeDashboardRepository repository;
  late DashboardBloc bloc;

  setUp(() {
    repository = _FakeDashboardRepository();
    bloc = DashboardBloc(GetDashboardUseCase(repository));
  });

  tearDown(() async {
    await bloc.close();
  });

  test('emits loading then loaded with API snapshot', () async {
    repository.result = Success(_snapshot());

    expectLater(
      bloc.stream,
      emitsInOrder([
        const DashboardLoading(),
        isA<DashboardLoaded>().having(
          (s) => s.snapshot.stats.totalEmployees,
          'totalEmployees',
          10,
        ),
      ]),
    );

    bloc.add(const DashboardRequested());
  });

  test('emits empty when API returns zero totals and no companies', () async {
    repository.result = Success(_snapshot(empty: true));

    expectLater(
      bloc.stream,
      emitsInOrder([
        const DashboardLoading(),
        const DashboardEmpty(),
      ]),
    );

    bloc.add(const DashboardRequested());
  });

  test('emits failure when dashboard API fails', () async {
    repository.result = const FailureResult(
      NetworkFailure(message: 'Network error', code: 'network'),
    );

    expectLater(
      bloc.stream,
      emitsInOrder([
        const DashboardLoading(),
        const DashboardFailure('Network error'),
      ]),
    );

    bloc.add(const DashboardRequested());
  });

  test('refresh reloads dashboard after loaded', () async {
    repository.result = Success(_snapshot());
    bloc.add(const DashboardRequested());
    await expectLater(
      bloc.stream,
      emitsThrough(isA<DashboardLoaded>()),
    );

    repository.result = Success(_snapshot(presentToday: 8));
    expectLater(
      bloc.stream,
      emitsInOrder([
        isA<DashboardLoaded>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<DashboardLoaded>().having(
          (s) => s.snapshot.stats.presentToday,
          'presentToday',
          8,
        ),
      ]),
    );
    bloc.add(const DashboardRefreshed());
  });
}

DashboardSnapshot _snapshot({
  bool empty = false,
  int presentToday = 7,
}) {
  if (empty) {
    return const DashboardSnapshot(
      date: '2026-08-04',
      agent: DashboardAgent(id: 1, name: 'Agent', mobile: '9'),
      stats: DashboardStats(
        totalEmployees: 0,
        presentToday: 0,
        absentToday: 0,
        notMarkedToday: 0,
        attendanceCoveragePercent: 0,
      ),
      companySummary: [],
      employeesToday: [],
    );
  }

  return DashboardSnapshot(
    date: '2026-08-04',
    agent: const DashboardAgent(id: 1, name: 'Agent One', mobile: '9000000001'),
    stats: DashboardStats(
      totalEmployees: 10,
      presentToday: presentToday,
      absentToday: 1,
      notMarkedToday: 2,
      attendanceCoveragePercent: 80,
    ),
    companySummary: const [
      CompanySummary(
        companyId: 7,
        companyName: 'Acme Security',
        totalEmployees: 4,
        present: 3,
        absent: 0,
        notMarked: 1,
      ),
    ],
    employeesToday: const [],
  );
}

class _FakeDashboardRepository implements DashboardRepository {
  Result<DashboardSnapshot> result = const FailureResult(
    NetworkFailure(message: 'unset', code: 'unset'),
  );

  @override
  Future<Result<DashboardSnapshot>> getDashboard() async => result;
}
