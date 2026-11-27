/// Canonical application **path** locations.
///
/// Single source of truth for deep links and `go` / `push` path arguments.
/// Pair with [AppRouteNames] for named navigation.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String companies = '/companies';
  static const String companyGuards = '/companies/:companyId/guards';
  static const String guards = '/guards';
  static const String addGuard = '/guards/add';
  static const String editGuard = '/guards/:guardId/edit';
  static const String guardProfile = '/guards/:guardId';
  static const String reports = '/reports';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String support = '/support';
  static const String supportTickets = '/support/tickets';
  static const String supportCreate = '/support/create';
  static const String supportTicketDetail = '/support/tickets/:ticketId';

  /// Builds a concrete company-scoped guards path for [companyId] (Phase 3).
  static String companyGuardsPath(int companyId, {String? companyName}) {
    final base = '/companies/$companyId/guards';
    if (companyName == null || companyName.trim().isEmpty) {
      return base;
    }
    return '$base?name=${Uri.encodeComponent(companyName.trim())}';
  }

  /// Builds a concrete guard profile path for [guardId].
  static String guardProfilePath(String guardId) => '/guards/$guardId';

  /// Builds a concrete edit-guard path for [guardId].
  static String editGuardPath(String guardId) => '/guards/$guardId/edit';

  /// Builds a concrete support ticket detail path for [ticketId].
  static String supportTicketDetailPath(int ticketId) =>
      '/support/tickets/$ticketId';
}
