import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

/// Registers low-level storage drivers for adapter implementations.
///
/// Application code must depend on `LocalStorage` / `SecureStorage`, not on
/// [HiveInterface] or [FlutterSecureStorage] directly.
/// [Hive.initFlutter] must complete in bootstrap before dependencies resolve.
@module
abstract class StorageModule {
  /// Hive driver used exclusively by `HiveStorage`.
  @lazySingleton
  HiveInterface get hive => Hive;

  /// Secure-storage driver used exclusively by `FlutterSecureStorageService`.
  @lazySingleton
  FlutterSecureStorage get secureStorage {
    return const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    );
  }
}
