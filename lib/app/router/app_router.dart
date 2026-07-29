import 'package:adithya_security_services/app/router/app_route_names.dart';
import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/router/observers/app_route_observer.dart';
import 'package:adithya_security_services/app/router/route_guards/auth_guard.dart';
import 'package:adithya_security_services/app/router/route_guards/splash_guard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

/// Application [GoRouter] composition root.
///
/// Owns the global route table, redirect pipeline, and navigation observers.
/// Feature pages are intentionally unimplemented — builders throw until each
/// feature delivers its presentation layer.
@lazySingleton
class AppRouter {
  AppRouter({
    required AuthGuard authGuard,
    required SplashGuard splashGuard,
    required AppRouteObserver routeObserver,
  })  : _authGuard = authGuard,
        _splashGuard = splashGuard,
        _routeObserver = routeObserver;

  final AuthGuard _authGuard;
  final SplashGuard _splashGuard;
  final AppRouteObserver _routeObserver;

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: kDebugMode,
    observers: <NavigatorObserver>[_routeObserver],
    redirect: _globalRedirect,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: AppRouteNames.splash,
        builder: _unimplemented(AppRouteNames.splash),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRouteNames.login,
        builder: _unimplemented(AppRouteNames.login),
      ),
      // Future: replace flat routes with ShellRoute for authenticated chrome
      // (bottom nav / drawer) — see ROUTING.md § ShellRoute strategy.
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRouteNames.dashboard,
        builder: _unimplemented(AppRouteNames.dashboard),
      ),
      GoRoute(
        path: AppRoutes.guards,
        name: AppRouteNames.guards,
        builder: _unimplemented(AppRouteNames.guards),
      ),
      GoRoute(
        path: AppRoutes.reports,
        name: AppRouteNames.reports,
        builder: _unimplemented(AppRouteNames.reports),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: AppRouteNames.notifications,
        builder: _unimplemented(AppRouteNames.notifications),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: AppRouteNames.profile,
        builder: _unimplemented(AppRouteNames.profile),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: AppRouteNames.settings,
        builder: _unimplemented(AppRouteNames.settings),
      ),
    ],
  );

  Future<String?> _globalRedirect(
    BuildContext context,
    GoRouterState state,
  ) async {
    final splashRedirect = await _splashGuard.redirect(context, state);
    if (splashRedirect != null) {
      return splashRedirect;
    }
    if (!context.mounted) {
      return null;
    }
    return _authGuard.redirect(context, state);
  }

  static Widget Function(BuildContext, GoRouterState) _unimplemented(
    String routeName,
  ) {
    return (BuildContext context, GoRouterState state) {
      throw UnimplementedError(
        'Route "$routeName" has no page yet. '
        'Wire the feature presentation layer before navigating here.',
      );
    };
  }
}
