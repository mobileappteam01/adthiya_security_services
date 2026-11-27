import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/config/app_flavor.dart';
import 'package:adithya_security_services/app/theme/app_theme.dart';
import 'package:adithya_security_services/core/error/failures/network_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:adithya_security_services/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:adithya_security_services/features/app_update/domain/services/app_platform_provider.dart';
import 'package:adithya_security_services/features/app_update/domain/services/app_version_provider.dart';
import 'package:adithya_security_services/features/app_update/domain/usecases/evaluate_app_update_use_case.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:adithya_security_services/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:adithya_security_services/features/dashboard/domain/usecases/get_dashboard_use_case.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:adithya_security_services/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/company_summary_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppEnvironment.resetForTest();
    AppEnvironment.initialize(flavor: AppFlavor.development);
  });

  tearDown(AppEnvironment.resetForTest);

  testWidgets('Home binds API stats and company rows; tap passes companyId',
      (tester) async {
    final repository = _FakeDashboardRepository()
      ..result = Success(
        const DashboardSnapshot(
          date: '2026-08-04',
          agent: DashboardAgent(
            id: 1,
            name: 'Agent One',
            mobile: '9000000001',
          ),
          stats: DashboardStats(
            totalEmployees: 10,
            presentToday: 7,
            absentToday: 1,
            notMarkedToday: 2,
            attendanceCoveragePercent: 80,
          ),
          companySummary: [
            CompanySummary(
              companyId: 7,
              companyName: 'Acme Security',
              totalEmployees: 4,
              present: 3,
              absent: 0,
              notMarked: 1,
            ),
            CompanySummary(
              companyId: 8,
              companyName: 'North Gate Co',
              totalEmployees: 5,
              present: 2,
              absent: 2,
              notMarked: 1,
            ),
          ],
          employeesToday: [],
        ),
      );

    int? selectedCompanyId;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DashboardPage(
          dashboardBloc: DashboardBloc(GetDashboardUseCase(repository)),
          appUpdateBloc: AppUpdateBloc(
            EvaluateAppUpdateUseCase(
              _FakeAppUpdateRepository(),
              _FakeVersionProvider(),
              _FakePlatformProvider(),
            ),
          ),
          onViewCompany: (id) => selectedCompanyId = id,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total Guards'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('Present'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Absent'), findsOneWidget);
    expect(find.text('Not Marked'), findsOneWidget);
    expect(find.text("Today's Companies"), findsOneWidget);
    expect(find.text("Today's Team"), findsNothing);
    expect(find.text('Acme Security'), findsOneWidget);
    expect(find.text('North Gate Co'), findsOneWidget);
    expect(find.byType(CompanySummaryTile), findsNWidgets(2));

    await tester.ensureVisible(find.text('North Gate Co'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('North Gate Co'));
    await tester.pump();
    expect(selectedCompanyId, 8);
  });

  testWidgets('CompanySummaryTile preserves companyId on tap', (tester) async {
    int? tappedId;
    const summary = CompanySummary(
      companyId: 42,
      companyName: 'Phase Two Co',
      totalEmployees: 3,
      present: 1,
      absent: 1,
      notMarked: 1,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: CompanySummaryTile(
            summary: summary,
            onTap: () => tappedId = summary.companyId,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Phase Two Co'));
    await tester.pump();
    expect(tappedId, 42);
  });
}

class _FakeDashboardRepository implements DashboardRepository {
  late Result<DashboardSnapshot> result;

  @override
  Future<Result<DashboardSnapshot>> getDashboard() async => result;
}

class _FakeAppUpdateRepository implements AppUpdateRepository {
  @override
  Future<Result<AppUpdateConfig>> getAppUpdate({String? platform}) async {
    return const FailureResult(
      NetworkFailure(message: 'skip', code: 'skip'),
    );
  }
}

class _FakeVersionProvider implements AppVersionProvider {
  @override
  Future<String> currentVersion() async => '1.0.0';
}

class _FakePlatformProvider implements AppPlatformProvider {
  @override
  String get appUpdatePlatform => 'android';
}
