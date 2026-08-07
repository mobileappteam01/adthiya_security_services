import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:equatable/equatable.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => const [];
}

final class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

final class DashboardEmpty extends DashboardState {
  const DashboardEmpty();
}

final class DashboardFailure extends DashboardState {
  const DashboardFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.snapshot, {this.isRefreshing = false});

  final DashboardSnapshot snapshot;
  final bool isRefreshing;

  DashboardLoaded copyWith({
    DashboardSnapshot? snapshot,
    bool? isRefreshing,
  }) {
    return DashboardLoaded(
      snapshot ?? this.snapshot,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [snapshot, isRefreshing];
}
