import 'dart:async';

import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

/// Port for authentication-aware route protection.
///
/// No session / login logic lives here. Concrete policies plug in later by
/// replacing [DeferredAuthGuard] via DI.
abstract interface class AuthGuard {
  /// Returns a redirect location when navigation must change; otherwise `null`.
  FutureOr<String?> redirect(BuildContext context, GoRouterState state);

  /// Whether [location] is reachable without an authenticated session.
  bool isPublicRoute(String location);
}

/// No-op auth guard used until authentication is implemented.
@LazySingleton(as: AuthGuard)
class DeferredAuthGuard implements AuthGuard {
  @override
  FutureOr<String?> redirect(BuildContext context, GoRouterState state) {
    // Extension point:
    // 1. Resolve session / token state from SecureStorage / AuthRepository.
    // 2. If unauthenticated and !isPublicRoute(state.matchedLocation),
    //    return AppRoutes.login.
    // 3. If authenticated and on login, return AppRoutes.dashboard.
    return null;
  }

  @override
  bool isPublicRoute(String location) {
    return location == AppRoutes.splash || location == AppRoutes.login;
  }
}
