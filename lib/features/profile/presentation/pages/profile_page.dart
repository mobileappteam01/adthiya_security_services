import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:adithya_security_services/features/profile/presentation/widgets/profile_settings_tile.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Agent profile / settings screen — UI only (no Bloc / API).
class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    this.onChangePassword,
    this.onNotificationPreferences,
    this.onLanguage,
    this.onHelpSupport,
    this.onLogout,
    this.onFabPressed,
  });

  final VoidCallback? onChangePassword;
  final VoidCallback? onNotificationPreferences;
  final VoidCallback? onLanguage;
  final VoidCallback? onHelpSupport;
  final VoidCallback? onLogout;
  final VoidCallback? onFabPressed;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _biometricEnabled = true;
  bool _darkModeEnabled = false;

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

    return AnnotatedRegion<SystemUiOverlayStyle>(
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
                        const ProfileHeaderCard(
                          name: 'John',
                          agentId: 'AG-8821',
                          guardsManaged: '42',
                          region: 'Seattle Central',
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
                          child: Column(
                            children: [
                              ProfileSettingsTile(
                                icon: Icons.lock_reset_outlined,
                                label: 'Change Password',
                                onTap: widget.onChangePassword ?? () {},
                              ),
                              ProfileSettingsTile(
                                icon: Icons.fingerprint,
                                label: 'Biometric Login',
                                trailing: Switch.adaptive(
                                  value: _biometricEnabled,
                                  activeColor: theme.colorScheme.primary,
                                  onChanged: (value) {
                                    setState(() => _biometricEnabled = value);
                                  },
                                ),
                              ),
                              ProfileSettingsTile(
                                icon: Icons.notifications_none_rounded,
                                label: 'Notification Preferences',
                                onTap:
                                    widget.onNotificationPreferences ?? () {},
                              ),
                              ProfileSettingsTile(
                                icon: Icons.dark_mode_outlined,
                                label: 'Dark Mode',
                                trailing: Switch.adaptive(
                                  value: _darkModeEnabled,
                                  activeColor: theme.colorScheme.primary,
                                  onChanged: (value) {
                                    setState(() => _darkModeEnabled = value);
                                  },
                                ),
                              ),
                              ProfileSettingsTile(
                                icon: Icons.language_outlined,
                                label: 'Language',
                                subtitle: 'English',
                                showDivider: false,
                                onTap: widget.onLanguage ?? () {},
                              ),
                            ],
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
    );
  }
}
