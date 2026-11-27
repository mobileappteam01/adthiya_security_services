/// Canonical GoRouter **name** identifiers.
///
/// Use these with `context.goNamed` / `pushNamed`. Never hard-code route name
/// strings in features or widgets.
abstract final class AppRouteNames {
  static const String splash = 'splash';
  static const String login = 'login';
  static const String dashboard = 'dashboard';
  static const String companyGuards = 'companyGuards';
  static const String guards = 'guards';
  static const String addGuard = 'addGuard';
  static const String editGuard = 'editGuard';
  static const String guardProfile = 'guardProfile';
  static const String reports = 'reports';
  static const String notifications = 'notifications';
  static const String profile = 'profile';
  static const String settings = 'settings';
  static const String support = 'support';
  static const String supportTickets = 'supportTickets';
  static const String supportCreate = 'supportCreate';
  static const String supportTicketDetail = 'supportTicketDetail';
}
