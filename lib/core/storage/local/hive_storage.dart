import 'package:adithya_security_services/core/error/exceptions/cache_exception.dart';
import 'package:adithya_security_services/core/storage/local/local_storage.dart';
import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

/// Hive-backed [LocalStorage] implementation.
///
/// Opens boxes lazily on first access. Features must inject [LocalStorage],
/// never [HiveInterface] / [Box].
@LazySingleton(as: LocalStorage)
class HiveStorage implements LocalStorage {
  HiveStorage(this._hive);

  final HiveInterface _hive;

  @override
  Future<void> save<T>(String box, String key, T value) async {
    try {
      final hiveBox = await _openBox(box);
      await hiveBox.put(key, value);
    } on CacheException {
      rethrow;
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to save "$key" in box "$box"',
        code: 'cache_save_failed',
        cause: error,
      );
    }
  }

  @override
  Future<T?> read<T>(String box, String key) async {
    try {
      final hiveBox = await _openBox(box);
      final value = hiveBox.get(key);
      if (value == null) {
        return null;
      }
      if (value is T) {
        return value;
      }
      throw CacheException(
        message: 'Value for "$key" in box "$box" is not of type $T',
        code: 'cache_type_mismatch',
      );
    } on CacheException {
      rethrow;
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to read "$key" from box "$box"',
        code: 'cache_read_failed',
        cause: error,
      );
    }
  }

  @override
  Future<void> delete(String box, String key) async {
    try {
      final hiveBox = await _openBox(box);
      await hiveBox.delete(key);
    } on CacheException {
      rethrow;
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to delete "$key" from box "$box"',
        code: 'cache_delete_failed',
        cause: error,
      );
    }
  }

  @override
  Future<void> clear(String box) async {
    try {
      final hiveBox = await _openBox(box);
      await hiveBox.clear();
    } on CacheException {
      rethrow;
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to clear box "$box"',
        code: 'cache_clear_failed',
        cause: error,
      );
    }
  }

  @override
  Future<bool> contains(String box, String key) async {
    try {
      final hiveBox = await _openBox(box);
      return hiveBox.containsKey(key);
    } on CacheException {
      rethrow;
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to check "$key" in box "$box"',
        code: 'cache_contains_failed',
        cause: error,
      );
    }
  }

  /// Opens [name] on demand. Boxes are not pre-opened at bootstrap.
  Future<Box<dynamic>> _openBox(String name) async {
    try {
      if (_hive.isBoxOpen(name)) {
        return _hive.box<dynamic>(name);
      }
      return _hive.openBox<dynamic>(name);
    } on Object catch (error, _) {
      throw CacheException(
        message: 'Failed to open Hive box "$name"',
        code: 'cache_box_open_failed',
        cause: error,
      );
    }
  }
}
