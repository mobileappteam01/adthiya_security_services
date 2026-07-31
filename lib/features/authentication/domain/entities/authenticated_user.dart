import 'package:equatable/equatable.dart';

/// Authenticated agent principal returned by the login flow.
final class AuthenticatedUser extends Equatable {
  const AuthenticatedUser({
    required this.id,
    required this.name,
    required this.mobile,
  });

  final int id;
  final String name;
  final String mobile;

  @override
  List<Object?> get props => [id, name, mobile];
}
