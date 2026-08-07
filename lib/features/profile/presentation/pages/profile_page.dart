import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/app/theme/app_theme_cubit.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:adithya_security_services/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:adithya_security_services/features/profile/presentation/bloc/profile_event.dart';
import 'package:adithya_security_services/features/profile/presentation/bloc/profile_state.dart';
import 'package:adithya_security_services/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:adithya_security_services/features/profile/presentation/widgets/profile_settings_tile.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Agent profile / settings screen — bound to [ProfileBloc] (local user only).
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.onHelpSupport,
    this.onLogout,
    this.onFabPressed,
    this.profileBloc,
  });

  final VoidCallback? onHelpSupport;
  final VoidCallback? onLogout;
  final VoidCallback? onFabPressed;

  /// Optional override for tests; production resolves via GetIt.
  final ProfileBloc? profileBloc;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileBloc _profileBloc;
  late final bool _ownsBloc;

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.profileBloc == null;
    _profileBloc = widget.profileBloc ?? getIt<ProfileBloc>();
    _profileBloc.add(const ProfileStarted());
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      _profileBloc.close();
    }
    super.dispose();
  }

  void _onTabSelected(AgentNavTab tab) {
    switch (tab) {
      case AgentNavTab.home:
        context.go(AppRoutes.dashboard);
      case AgentNavTab.guards:
        context.go(AppRoutes.guards);
      case AgentNavTab.reports:
        context.go(AppRoutes.reports);
      case AgentNavTab.profile:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = AppResponsive.pagePaddingOf(context);

    return BlocProvider.value(
      value: _profileBloc,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: theme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: AppScaffold(
          backgroundColor: theme.colorScheme.surface,
          bottomNavigationBar: AgentBottomNav(
            currentTab: AgentNavTab.profile,
            onTabSelected: _onTabSelected,
            onFabPressed: widget.onFabPressed ?? () {},
          ),
          body: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    pad,
                    AppSpacing.md,
                    pad,
                    AppSpacing.xxl,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: AppResponsive.contentMaxWidthOf(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BlocBuilder<ProfileBloc, ProfileState>(
                            buildWhen: (previous, current) =>
                                previous != current,
                            builder: (context, state) {
                              final user = switch (state) {
                                ProfileReady(:final user) => user,
                                _ => null,
                              };
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _ProfileHeader(user: user),
                                  if (state is ProfileFailure) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      state.message,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.error,
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'ACCOUNT SETTINGS',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppCard(
                            padding: EdgeInsets.zero,
                            borderRadius: AppRadius.lgAll,
                            child: BlocBuilder<AppThemeCubit, ThemeMode>(
                              builder: (context, themeMode) {
                                return ProfileSettingsTile(
                                  icon: Icons.dark_mode_outlined,
                                  label: 'Dark Mode',
                                  showDivider: false,
                                  trailing: Switch.adaptive(
                                    value: themeMode == ThemeMode.dark,
                                    activeColor: theme.colorScheme.primary,
                                    onChanged: (enabled) {
                                      context
                                          .read<AppThemeCubit>()
                                          .setDarkMode(enabled: enabled);
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'SUPPORT',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppCard(
                            padding: EdgeInsets.zero,
                            borderRadius: AppRadius.lgAll,
                            child: Column(
                              children: [
                                ProfileSettingsTile(
                                  icon: Icons.help_outline_rounded,
                                  label: 'Help & Support',
                                  trailing: Icon(
                                    Icons.open_in_new_rounded,
                                    size: AppDimensions.iconMd,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  onTap: widget.onHelpSupport ?? () {},
                                ),
                                ProfileSettingsTile(
                                  icon: Icons.logout_rounded,
                                  label: 'Logout',
                                  iconColor: theme.colorScheme.error,
                                  labelColor: theme.colorScheme.error,
                                  showDivider: false,
                                  trailing: const SizedBox.shrink(),
                                  onTap: widget.onLogout ??
                                      () => context.go(AppRoutes.login),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AuthenticatedUser? user;

  @override
  Widget build(BuildContext context) {
    final resolved = user;
    return ProfileHeaderCard(
      name: resolved?.name ?? '—',
      agentId: resolved?.displayAgentId ?? '—',
      mobile: resolved?.mobile ?? '—',
      email: (resolved?.email.trim().isNotEmpty ?? false)
          ? resolved!.email
          : '—',
    );
  }
}
