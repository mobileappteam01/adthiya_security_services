import 'package:adithya_security_services/core/error/exceptions/cache_exception.dart';
import 'package:adithya_security_services/core/storage/secure/secure_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// `FlutterSecureStorage`-backed [SecureStorage] implementation.
///
/// Features must inject [SecureStorage], never [FlutterSecureStorage].
@LazySingleton(as: SecureStorage)
class FlutterSecureStorageService implements SecureStorage {
  FlutterSecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  @override
  Future<void> saveToken(String token) => _write(_accessTokenKey, token);

  @override
  Future<String?> readToken() => _read(_accessTokenKey);

  @override
  Future<void> saveRefreshToken(String token) =>
      _write(_refreshTokenKey, token);

  @override
  Future<String?> readRefreshToken() => _read(_refreshTokenKey);

  @override
  Future<void> deleteToken() => _delete(_accessTokenKey);

  @override
  Future<void> clear() async {
    try {
      await Future.wait<void>([
        _storage.delete(key: _accessTokenKey),
        _storage.delete(key: _refreshTokenKey),
      ]);
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to clear secure storage tokens',
        code: 'secure_clear_failed',
        cause: error,
      );
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to write secure key "$key"',
        code: 'secure_write_failed',
        cause: error,
      );
    }
  }

  Future<String?> _read(String key) async {
    try {
      return _storage.read(key: key);
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to read secure key "$key"',
        code: 'secure_read_failed',
        cause: error,
      );
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _storage.delete(key: key);
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to delete secure key "$key"',
        code: 'secure_delete_failed',
        cause: error,
      );
    }
  }
}
