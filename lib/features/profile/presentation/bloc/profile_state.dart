import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:equatable/equatable.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => const [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

/// Locally loaded profile — no network; [user] is null when not persisted.
final class ProfileReady extends ProfileState {
  const ProfileReady(this.user);

  final AuthenticatedUser? user;

  @override
  List<Object?> get props => [user];
}

final class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
