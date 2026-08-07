import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:equatable/equatable.dart';

sealed class GuardProfileState extends Equatable {
  const GuardProfileState();

  @override
  List<Object?> get props => const [];
}

final class GuardProfileInitial extends GuardProfileState {
  const GuardProfileInitial();
}

final class GuardProfileLoading extends GuardProfileState {
  const GuardProfileLoading();
}

final class GuardProfileFailure extends GuardProfileState {
  const GuardProfileFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class GuardProfileLoaded extends GuardProfileState {
  const GuardProfileLoaded(this.detail);

  final GuardEmployeeDetail detail;

  @override
  List<Object?> get props => [detail];
}
