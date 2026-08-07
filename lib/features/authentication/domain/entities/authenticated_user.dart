import 'package:equatable/equatable.dart';

/// Authenticated agent principal returned by the login flow.
final class AuthenticatedUser extends Equatable {
  const AuthenticatedUser({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
  });

  final int id;
  final String name;
  final String mobile;
  final String email;

  String get displayAgentId => 'AG-$id';

  @override
  List<Object?> get props => [id, name, mobile, email];
}
