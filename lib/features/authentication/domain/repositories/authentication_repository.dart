import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';

/// Domain port for authentication session operations.
abstract interface class AuthenticationRepository {
  /// Authenticates with [mobile] and [password].
  Future<Result<AuthenticatedUser>> login({
    required String mobile,
    required String password,
  });

  /// Revokes the current session and clears local credentials.
  Future<Result<void>> logout();
}
