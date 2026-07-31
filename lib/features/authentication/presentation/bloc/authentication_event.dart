import 'package:equatable/equatable.dart';

/// Presentation events for the authentication journey.
sealed class AuthenticationEvent extends Equatable {
  const AuthenticationEvent();

  @override
  List<Object?> get props => [];
}

/// User submitted login credentials.
final class AuthenticationLoginSubmitted extends AuthenticationEvent {
  const AuthenticationLoginSubmitted({
    required this.mobile,
    required this.password,
  });

  final String mobile;
  final String password;

  @override
  List<Object?> get props => [mobile, password];
}
