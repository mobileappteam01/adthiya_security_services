import 'dart:async';

import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/core/storage/secure/secure_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

/// Port for authentication-aware route protection.
abstract interface class AuthGuard {
  /// Returns a redirect location when navigation must change; otherwise `null`.
  FutureOr<String?> redirect(BuildContext context, GoRouterState state);

  /// Whether [location] is reachable without an authenticated session.
  bool isPublicRoute(String location);
}

/// Session-aware auth guard backed by SecureStorage access token.
@LazySingleton(as: AuthGuard)
class DeferredAuthGuard implements AuthGuard {
  DeferredAuthGuard(this._secureStorage);

  final SecureStorage _secureStorage;

  @override
  FutureOr<String?> redirect(BuildContext context, GoRouterState state) async {
    final token = await _secureStorage.readToken();
    final authenticated = token != null && token.trim().isNotEmpty;
    final location = state.matchedLocation;

    if (!authenticated && !isPublicRoute(location)) {
      return AppRoutes.login;
    }

    if (authenticated && location == AppRoutes.login) {
      return AppRoutes.dashboard;
    }

    return null;
  }

  @override
  bool isPublicRoute(String location) {
    return location == AppRoutes.splash || location == AppRoutes.login;
  }
}
