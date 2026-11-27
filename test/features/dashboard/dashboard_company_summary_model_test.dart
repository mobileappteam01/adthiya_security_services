import 'package:adithya_security_services/features/dashboard/data/models/dashboard_snapshot_model.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _payload({
  required Map<String, dynamic> stats,
  required List<Map<String, dynamic>> companySummary,
  List<Map<String, dynamic>> employeesToday = const [],
}) {
  return <String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'date': '2026-08-04',
      'agent': <String, dynamic>{
        'id': 1,
        'name': 'Agent One',
        'mobile': '9000000001',
        'email': 'agent1@example.com',
      },
      'stats': stats,
      'company_summary': companySummary,
      'employees_today': employeesToday,
    },
  };
}

void main() {
  group('DashboardSnapshotModel stats mapping', () {
    test('maps stats fields from API without deriving values', () {
      final model = DashboardSnapshotModel.fromJson(
        _payload(
          stats: <String, dynamic>{
            'total_employees': 10,
            'present_today': 7,
            'absent_today': 1,
            'not_marked_today': 2,
            'attendance_coverage_percent': 80.0,
          },
          companySummary: const [],
        ),
        resolvePhotoUrl: (url) => url,
      );

      final stats = model.toEntity().stats;
      expect(stats.totalEmployees, 10);
      expect(stats.presentToday, 7);
      expect(stats.absentToday, 1);
      expect(stats.notMarkedToday, 2);
      expect(stats.attendanceCoveragePercent, 80.0);
    });
  });

  group('DashboardSnapshotModel company_summary mapping', () {
    test('maps company_summary and employees_today company fields', () {
      final model = DashboardSnapshotModel.fromJson(
        _payload(
          stats: <String, dynamic>{
            'total_employees': 10,
            'present_today': 7,
            'absent_today': 1,
            'not_marked_today': 2,
            'attendance_coverage_percent': 80.0,
          },
          companySummary: [
            <String, dynamic>{
              'company_id': 7,
              'company_name': 'Acme Security',
              'total_employees': 4,
              'present': 3,
              'absent': 0,
              'not_marked': 1,
            },
          ],
          employeesToday: [
            <String, dynamic>{
              'id': 12,
              'name': 'Suresh',
              'company_id': 7,
              'company_name': 'Acme Security',
              'photo_url': '/storage/employees/photos/xxx.jpg',
              'today_status': 'present',
              'shift': 'day',
            },
          ],
        ),
        resolvePhotoUrl: (url) => url == null ? null : 'https://cdn$url',
      );

      final snapshot = model.toEntity();
      expect(snapshot.stats.totalEmployees, 10);
      expect(snapshot.companySummary, hasLength(1));
      expect(snapshot.companySummary.single.companyId, 7);
      expect(snapshot.companySummary.single.companyName, 'Acme Security');
      expect(snapshot.employeesToday.single.companyName, 'Acme Security');
      expect(snapshot.employeesToday.single.todayShift, GuardAttendanceShift.day);
      expect(
        snapshot.employeesToday.single.todayStatus,
        DashboardEmployeeTodayStatus.present,
      );
      expect(
        snapshot.employeesToday.single.photoUrl,
        'https://cdn/storage/employees/photos/xxx.jpg',
      );
    });

    test('supports empty company_summary', () {
      final model = DashboardSnapshotModel.fromJson(
        _payload(
          stats: <String, dynamic>{
            'total_employees': 0,
            'present_today': 0,
            'absent_today': 0,
            'not_marked_today': 0,
            'attendance_coverage_percent': 0.0,
          },
          companySummary: const [],
        ),
        resolvePhotoUrl: (url) => url,
      );

      final snapshot = model.toEntity();
      expect(snapshot.companySummary, isEmpty);
      expect(snapshot.isEmpty, isTrue);
    });

    test('maps multiple companies with preserved companyId values', () {
      final model = DashboardSnapshotModel.fromJson(
        _payload(
          stats: <String, dynamic>{
            'total_employees': 9,
            'present_today': 5,
            'absent_today': 2,
            'not_marked_today': 2,
            'attendance_coverage_percent': 77.8,
          },
          companySummary: [
            <String, dynamic>{
              'company_id': 7,
              'company_name': 'Acme Security',
              'total_employees': 4,
              'present': 3,
              'absent': 0,
              'not_marked': 1,
            },
            <String, dynamic>{
              'company_id': 8,
              'company_name': 'North Gate Co',
              'total_employees': 5,
              'present': 2,
              'absent': 2,
              'not_marked': 1,
            },
          ],
        ),
        resolvePhotoUrl: (url) => url,
      );

      final companies = model.toEntity().companySummary;
      expect(companies, hasLength(2));
      expect(companies.map((c) => c.companyId), [7, 8]);
      expect(companies.map((c) => c.companyName), [
        'Acme Security',
        'North Gate Co',
      ]);
      expect(companies[1].present, 2);
      expect(companies[1].absent, 2);
      expect(companies[1].notMarked, 1);
    });
  });
}
