import 'package:adithya_security_services/app/router/app_route_names.dart';
import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/router/observers/app_route_observer.dart';
import 'package:adithya_security_services/app/router/route_guards/auth_guard.dart';
import 'package:adithya_security_services/app/router/route_guards/splash_guard.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/authentication/domain/usecases/logout_use_case.dart';
import 'package:adithya_security_services/features/authentication/presentation/bloc/authentication_bloc.dart';
import 'package:adithya_security_services/features/authentication/presentation/pages/login_page.dart';
import 'package:adithya_security_services/features/authentication/presentation/pages/splash_page.dart';
import 'package:adithya_security_services/features/companies/presentation/pages/company_list_page.dart';
import 'package:adithya_security_services/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:adithya_security_services/features/guards/presentation/pages/add_guard_page.dart';
import 'package:adithya_security_services/features/guards/presentation/pages/edit_guard_page.dart';
import 'package:adithya_security_services/features/guards/presentation/pages/guard_profile_page.dart';
import 'package:adithya_security_services/features/guards/presentation/pages/guards_page.dart';
import 'package:adithya_security_services/features/notifications/presentation/pages/notifications_page.dart';
import 'package:adithya_security_services/features/profile/presentation/pages/profile_page.dart';
import 'package:adithya_security_services/features/reports/presentation/pages/reports_page.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/pages/create_support_ticket_page.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/pages/support_hub_page.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/pages/support_ticket_detail_page.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/pages/support_tickets_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';

/// Application [GoRouter] composition root.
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
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRouteNames.login,
        builder: (context, state) => BlocProvider(
          create: (_) => getIt<AuthenticationBloc>(),
          child: const LoginPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRouteNames.dashboard,
        builder: (context, state) => DashboardPage(
          onNavGuards: () => context.go(AppRoutes.guards),
          onNavReports: () => context.go(AppRoutes.reports),
          onNavProfile: () => context.go(AppRoutes.profile),
          onViewAllGuards: () => context.go(AppRoutes.guards),
          onSeeAllCompanies: () => context.go(AppRoutes.guards),
          onViewCompany: (companyId) => context.push(
            AppRoutes.companyGuardsPath(companyId),
          ),
          onFabPressed: () => context.push(AppRoutes.addGuard),
          onNotifications: () => context.push(AppRoutes.notifications),
        ),
      ),
      GoRoute(
        path: AppRoutes.guards,
        name: AppRouteNames.guards,
        builder: (context, state) => CompanyListPage(
          onCompanySelected: (companyId) {
            // Name is resolved on the company list tile path; dashboard taps
            // use companyId only per CompanyNavigationContract.
            context.push(AppRoutes.companyGuardsPath(companyId));
          },
          onNavReports: () => context.go(AppRoutes.reports),
          onNavProfile: () => context.go(AppRoutes.profile),
          onFabPressed: () => context.push(AppRoutes.addGuard),
        ),
      ),
      GoRoute(
        path: AppRoutes.companyGuards,
        name: AppRouteNames.companyGuards,
        builder: (context, state) {
          final companyId =
              int.tryParse(state.pathParameters['companyId'] ?? '') ?? 0;
          final companyName = state.uri.queryParameters['name'];
          return GuardsPage(
            companyId: companyId,
            companyName: companyName,
            onViewProfile: (guardId) => context.push(
              AppRoutes.guardProfilePath(guardId),
            ),
            onNavCompanies: () => context.go(AppRoutes.guards),
            onNavReports: () => context.go(AppRoutes.reports),
            onNavProfile: () => context.go(AppRoutes.profile),
            onFabPressed: () => context.push(AppRoutes.addGuard),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.addGuard,
        name: AppRouteNames.addGuard,
        builder: (context, state) => AddGuardPage(
          onNavReports: () => context.go(AppRoutes.reports),
          onNavProfile: () => context.go(AppRoutes.profile),
          onFabPressed: () => context.push(AppRoutes.addGuard),
        ),
      ),
      GoRoute(
        path: AppRoutes.editGuard,
        name: AppRouteNames.editGuard,
        builder: (context, state) {
          final guardId = state.pathParameters['guardId'] ?? 'GS-102';
          return EditGuardPage(
            guardId: guardId,
            onNavReports: () => context.go(AppRoutes.reports),
            onNavProfile: () => context.go(AppRoutes.profile),
            onFabPressed: () => context.push(AppRoutes.addGuard),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.guardProfile,
        name: AppRouteNames.guardProfile,
        builder: (context, state) {
          final guardId = state.pathParameters['guardId'] ?? 'GS-102';
          return GuardProfilePage(
            guardId: guardId,
            onFabPressed: () => context.push(AppRoutes.addGuard),
            onNavReports: () => context.go(AppRoutes.reports),
            onNavProfile: () => context.go(AppRoutes.profile),
            onEditContact: () => context.push(
              AppRoutes.editGuardPath(guardId),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.reports,
        name: AppRouteNames.reports,
        builder: (context, state) => ReportsPage(
          onFabPressed: () => context.push(AppRoutes.addGuard),
          onNavProfile: () => context.go(AppRoutes.profile),
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: AppRouteNames.notifications,
        builder: (context, state) => NotificationsPage(
          onFabPressed: () => context.push(AppRoutes.addGuard),
          onNavProfile: () => context.go(AppRoutes.profile),
        ),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: AppRouteNames.profile,
        builder: (context, state) => ProfilePage(
          onFabPressed: () => context.push(AppRoutes.addGuard),
          onHelpSupport: () => context.push(AppRoutes.support),
          onLogout: () {
            getIt<LogoutUseCase>().execute().then((_) {
              if (context.mounted) {
                context.go(AppRoutes.login);
              }
            });
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.support,
        name: AppRouteNames.support,
        builder: (context, state) => SupportHubPage(
          onCreateTicket: () => context.push(AppRoutes.supportCreate),
          onViewTickets: () => context.push(AppRoutes.supportTickets),
        ),
      ),
      GoRoute(
        path: AppRoutes.supportTickets,
        name: AppRouteNames.supportTickets,
        builder: (context, state) => SupportTicketsPage(
          onCreateTicket: () => context.push(AppRoutes.supportCreate),
          onTicketSelected: (ticketId) => context.push(
            AppRoutes.supportTicketDetailPath(ticketId),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.supportCreate,
        name: AppRouteNames.supportCreate,
        builder: (context, state) => CreateSupportTicketPage(
          onCreated: (ticketId) {
            context.pushReplacement(
              AppRoutes.supportTicketDetailPath(ticketId),
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.supportTicketDetail,
        name: AppRouteNames.supportTicketDetail,
        builder: (context, state) {
          final rawId = state.pathParameters['ticketId'] ?? '0';
          final ticketId = int.tryParse(rawId) ?? 0;
          return SupportTicketDetailPage(ticketId: ticketId);
        },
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
