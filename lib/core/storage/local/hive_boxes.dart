/// Central registry of Hive box names.
///
/// Features and data sources must reference these constants instead of
/// hard-coding strings. Boxes are not opened here — opening is deferred to
/// [HiveStorage] on first use.
abstract final class HiveBoxes {
  static const String settings = 'settings';
  static const String cache = 'cache';
  static const String user = 'user';
  static const String notifications = 'notifications';

  /// All known box names (useful for maintenance / future migrations).
  static const List<String> all = <String>[
    settings,
    cache,
    user,
    notifications,
  ];
}
