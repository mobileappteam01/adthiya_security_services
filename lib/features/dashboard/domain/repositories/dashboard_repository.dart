import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';

// ignore: one_member_abstracts -- intentional port for DIP / Injectable binding
abstract interface class DashboardRepository {
  Future<Result<DashboardSnapshot>> getDashboard();
}
