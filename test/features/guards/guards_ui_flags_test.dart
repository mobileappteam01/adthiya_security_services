import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/config/app_flavor.dart';
import 'package:adithya_security_services/app/theme/app_theme.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_contact_info_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_performance_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_profile_header.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/personnel_filter_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppEnvironment.resetForTest();
    AppEnvironment.initialize(flavor: AppFlavor.development);
  });

  tearDown(AppEnvironment.resetForTest);

  testWidgets('personnel filter bar has ALL/PRESENT/ABSENT only',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: PersonnelFilterBar(
            selected: PersonnelFilter.all,
            onSelected: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('ALL'), findsOneWidget);
    expect(find.text('PRESENT'), findsOneWidget);
    expect(find.text('ABSENT'), findsOneWidget);
    expect(find.text('EXTRA HOURS'), findsNothing);
  });

  testWidgets('guard profile hides call/message/edit/incident by default',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                GuardProfileHeader(
                  name: 'Test Guard',
                  guardId: 'G-1',
                  role: 'Guard',
                  onCall: () {},
                  onMessage: () {},
                ),
                GuardContactInfoCard(
                  phone: '999',
                  email: 'a@b.com',
                  address: 'Addr',
                  onEdit: () {},
                ),
                const GuardPerformanceCard(
                  attendanceRate: '95%',
                  attendanceDelta: '+2%',
                  workingDays: '10',
                  absentDays: '1',
                  incidentValues: [1, 2, 3, 4],
                  incidentLabels: ['W1', 'W2', 'W3', 'W4'],
                  incidentPeriodLabel: 'This month',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Call'), findsNothing);
    expect(find.text('Message'), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Incident Reports Trend'), findsNothing);
    expect(find.text('LATE ARRIVALS'), findsNothing);
    expect(find.text('EXTRA HOURS'), findsNothing);
    expect(AppEnvironment.enableGuardProfileCall, isFalse);
    expect(AppEnvironment.enableGuardProfileMessage, isFalse);
    expect(AppEnvironment.enableGuardProfileEdit, isFalse);
    expect(AppEnvironment.enableGuardIncidentReports, isFalse);
  });
}
