/// Port for sensitive credential / token persistence.
///
/// Features and repositories depend on this abstraction only — never on
/// `FlutterSecureStorage`.
abstract interface class SecureStorage {
  /// Persists the access token.
  Future<void> saveToken(String token);

  /// Reads the access token, or `null` if absent.
  Future<String?> readToken();

  /// Persists the refresh token.
  Future<void> saveRefreshToken(String token);

  /// Reads the refresh token, or `null` if absent.
  Future<String?> readRefreshToken();

  /// Deletes the access token only.
  Future<void> deleteToken();

  /// Deletes all managed secure keys (access + refresh).
  Future<void> clear();
}
