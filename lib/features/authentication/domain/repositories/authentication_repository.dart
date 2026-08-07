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

  /// Whether a non-empty access token exists in SecureStorage.
  Future<Result<bool>> hasActiveSession();

  /// Returns the authenticated agent from memory, or LocalStorage when cold.
  ///
  /// Does not perform any network call.
  Future<Result<AuthenticatedUser?>> getCurrentUser();
}
