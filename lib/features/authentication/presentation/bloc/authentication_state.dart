import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:equatable/equatable.dart';

/// Presentation states for the authentication journey.
sealed class AuthenticationState extends Equatable {
  const AuthenticationState();

  @override
  List<Object?> get props => [];
}

final class AuthenticationInitial extends AuthenticationState {
  const AuthenticationInitial();
}

final class AuthenticationLoading extends AuthenticationState {
  const AuthenticationLoading();
}

final class AuthenticationSuccess extends AuthenticationState {
  const AuthenticationSuccess(this.user);

  final AuthenticatedUser user;

  @override
  List<Object?> get props => [user];
}

final class AuthenticationFailure extends AuthenticationState {
  const AuthenticationFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
