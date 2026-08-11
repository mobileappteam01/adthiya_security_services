import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/config/app_flavor.dart';
import 'package:adithya_security_services/app/theme/app_theme.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_performance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppEnvironment.resetForTest();
    AppEnvironment.initialize(flavor: AppFlavor.development);
  });

  tearDown(AppEnvironment.resetForTest);

  testWidgets(
    'performance card shows attendance metrics only (no late/extra hours)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: GuardPerformanceCard(
                attendanceRate: '95%',
                attendanceDelta: '+2%',
                workingDays: '10',
                absentDays: '1',
                incidentValues: [1, 2, 3],
                incidentLabels: ['W1', 'W2', 'W3'],
              ),
            ),
          ),
        ),
      );

      expect(find.text('ATTENDANCE RATE'), findsOneWidget);
      expect(find.text('WORKING DAYS'), findsOneWidget);
      expect(find.text('ABSENT DAYS'), findsOneWidget);
      expect(find.text('LATE ARRIVALS'), findsNothing);
      expect(find.text('EXTRA HOURS'), findsNothing);
      expect(find.text('Incident Reports Trend'), findsNothing);
    },
  );
}
