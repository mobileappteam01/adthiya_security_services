import 'package:adithya_security_services/app/theme/app_theme.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/team_member_tile.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/todays_attendance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets("shows Today's Attendance title and non-tappable date",
      (tester) async {
    var dateTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: GestureDetector(
            onTap: () => dateTapped = true,
            child: const TodaysAttendanceCard(
              labels: ['Site A', 'Site B'],
              values: [3, 5],
              periodLabel: '2026-08-10',
            ),
          ),
        ),
      ),
    );

    expect(find.text("Today's Attendance"), findsOneWidget);
    expect(find.text('Weekly Attendance'), findsNothing);
    expect(find.text('2026-08-10'), findsOneWidget);

    // Date is display-only (no InkWell / GestureDetector on the period row).
    await tester.tap(find.text('2026-08-10'));
    await tester.pump();
    // Outer GestureDetector may receive the tap; the period itself has no
    // dedicated onTap handler — assert there is no InkWell around the date.
    expect(find.byType(InkWell), findsNothing);
    expect(dateTapped, isTrue);
  });

  testWidgets('team member tile invokes onView for any status', (tester) async {
    String? viewedId;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: TeamMemberTile(
            name: 'Ravi',
            subtitle: '12 • Gate',
            status: TeamMemberStatus.absent,
            onCall: () {},
            onView: () => viewedId = '12',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ravi'));
    await tester.pump();

    expect(viewedId, '12');
  });
}
