import 'package:adithya_security_services/features/dashboard/data/models/dashboard_snapshot_model.dart';

// ignore: one_member_abstracts -- intentional port for DIP / Injectable binding
abstract interface class DashboardRemoteDataSource {
  Future<DashboardSnapshotModel> getDashboard();
}
