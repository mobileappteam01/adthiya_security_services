import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Abstraction for reading the current access token.
///
/// Auth / login features own the concrete source (secure storage, memory
/// cache, etc.). Networking only depends on this port (Dependency Inversion).
// ignore: one_member_abstracts -- intentional port for DIP / Injectable binding
abstract interface class AuthTokenProvider {
  /// Returns a bearer token when the user is authenticated; otherwise `null`.
  Future<String?> getAccessToken();
}

/// No-op provider for tests / offline stubs.
///
/// Production binds [SecureStorageAuthTokenProvider] instead.
class EmptyAuthTokenProvider implements AuthTokenProvider {
  @override
  Future<String?> getAccessToken() async => null;
}

/// Injects an `Authorization` header when a token is available.
///
/// Does not perform login, refresh, or session management. Those concerns
/// belong to the authentication feature via [AuthTokenProvider].
@lazySingleton
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenProvider);

  final AuthTokenProvider _tokenProvider;

  static const String _authorizationHeader = 'Authorization';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenProvider.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers[_authorizationHeader] = 'Bearer $token';
    }
    handler.next(options);
  }
}
