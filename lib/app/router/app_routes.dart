/// Canonical application **path** locations.
///
/// Single source of truth for deep links and `go` / `push` path arguments.
/// Pair with [AppRouteNames] for named navigation.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String guards = '/guards';
  static const String reports = '/reports';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String settings = '/settings';
}
