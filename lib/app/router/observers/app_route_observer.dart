import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

/// Central [NavigatorObserver] for navigation lifecycle hooks.
///
/// Logs route transitions in non-release builds. Analytics / crash-reporting
/// integrations plug into these methods later without changing call sites.
@lazySingleton
class AppRouteObserver extends NavigatorObserver {
  AppRouteObserver()
      : _logger = Logger(
          printer: PrettyPrinter(
            methodCount: 0,
            errorMethodCount: 3,
            lineLength: 100,
          ),
        );

  final Logger _logger;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log('didPush', route, previousRoute);
    // Extension point: analytics.screenView(route.settings.name)
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log('didPop', route, previousRoute);
    // Extension point: analytics.screenView(previousRoute?.settings.name)
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _log('didReplace', newRoute, oldRoute);
    // Extension point: analytics.screenView(newRoute?.settings.name)
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _log('didRemove', route, previousRoute);
  }

  void _log(
    String event,
    Route<dynamic>? route,
    Route<dynamic>? previousRoute,
  ) {
    if (kReleaseMode) {
      return;
    }
    _logger.d(
      [
        'NAV $event',
        'route: ${_describe(route)}',
        'previous: ${_describe(previousRoute)}',
      ].join('\n'),
    );
  }

  String _describe(Route<dynamic>? route) {
    if (route == null) {
      return 'null';
    }
    return route.settings.name ?? route.settings.toString();
  }
}
