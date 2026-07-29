import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

/// Port for cold-start / bootstrap routing decisions.
///
/// Determines whether the user should remain on splash, continue to login, or
/// enter the main shell. No startup business logic is implemented yet.
abstract interface class SplashGuard {
  /// Returns a redirect location when startup routing must change; otherwise
  /// `null` to keep the current matched location.
  FutureOr<String?> redirect(BuildContext context, GoRouterState state);

  /// Whether splash processing is still in progress.
  bool get isBootstrapping;
}

/// No-op splash guard used until startup orchestration is implemented.
@LazySingleton(as: SplashGuard)
class DeferredSplashGuard implements SplashGuard {
  @override
  bool get isBootstrapping => false;

  @override
  FutureOr<String?> redirect(BuildContext context, GoRouterState state) {
    // Extension point:
    // 1. Await remote config / local session hydration.
    // 2. While [isBootstrapping], keep AppRoutes.splash.
    // 3. When ready, redirect to login or the authenticated shell entry.
    return null;
  }
}
