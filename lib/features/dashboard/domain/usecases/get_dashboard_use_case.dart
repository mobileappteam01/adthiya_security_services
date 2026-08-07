import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:adithya_security_services/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetDashboardUseCase {
  GetDashboardUseCase(this._repository);

  final DashboardRepository _repository;

  Future<Result<DashboardSnapshot>> execute() => _repository.getDashboard();
}
