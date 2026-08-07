import 'package:equatable/equatable.dart';

sealed class GuardProfileEvent extends Equatable {
  const GuardProfileEvent();

  @override
  List<Object?> get props => const [];
}

final class GuardProfileRequested extends GuardProfileEvent {
  const GuardProfileRequested(this.employeeId);

  final int employeeId;

  @override
  List<Object?> get props => [employeeId];
}

final class GuardProfileRefreshed extends GuardProfileEvent {
  const GuardProfileRefreshed();
}
