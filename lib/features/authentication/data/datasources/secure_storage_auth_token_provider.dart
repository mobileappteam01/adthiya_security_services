import 'package:adithya_security_services/core/network/interceptors/auth_interceptor.dart';
import 'package:adithya_security_services/core/storage/secure/secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Reads the bearer token persisted by the login flow.
@LazySingleton(as: AuthTokenProvider)
class SecureStorageAuthTokenProvider implements AuthTokenProvider {
  SecureStorageAuthTokenProvider(this._secureStorage);

  final SecureStorage _secureStorage;

  @override
  Future<String?> getAccessToken() => _secureStorage.readToken();
}
