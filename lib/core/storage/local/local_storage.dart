/// Port for non-sensitive local key-value persistence.
///
/// Features and repositories depend on this abstraction only — never on Hive.
abstract interface class LocalStorage {
  /// Persists [value] under [key] inside [box].
  Future<void> save<T>(String box, String key, T value);

  /// Reads a value of type [T] for [key] from [box], or `null` if absent.
  Future<T?> read<T>(String box, String key);

  /// Removes [key] from [box].
  Future<void> delete(String box, String key);

  /// Clears every entry in [box].
  Future<void> clear(String box);

  /// Whether [box] contains [key].
  Future<bool> contains(String box, String key);
}
