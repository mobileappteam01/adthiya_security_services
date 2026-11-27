import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Notifications inbox — UI only (no Bloc / API).
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({
    super.key,
    this.onClearAll,
    this.onNotificationTap,
    this.onReviewLeave,
    this.onDismissLeave,
    this.onFabPressed,
    this.onNavGuards,
    this.onNavReports,
    this.onNavProfile,
  });

  final VoidCallback? onClearAll;
  final ValueChanged<String>? onNotificationTap;
  final VoidCallback? onReviewLeave;
  final VoidCallback? onDismissLeave;
  final VoidCallback? onFabPressed;
  final VoidCallback? onNavGuards;
  final VoidCallback? onNavReports;
  final VoidCallback? onNavProfile;

  void _onTabSelected(BuildContext context, AgentNavTab tab) {
    switch (tab) {
      case AgentNavTab.home:
        context.go(AppRoutes.dashboard);
      case AgentNavTab.guards:
        (onNavGuards ?? () => context.go(AppRoutes.guards))();
      case AgentNavTab.reports:
        (onNavReports ?? () => context.go(AppRoutes.reports))();
      case AgentNavTab.profile:
        onNavProfile?.call();
    }
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.dashboard);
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
        title: 'Notifications',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _handleBack(context),
        ),
        actions: [
          TextButton(
            onPressed: onClearAll ?? () {},
            child: Text(
              'Clear All',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        backgroundColor: theme.colorScheme.surface,
        bottomNavigationBar: AgentBottomNav(
          currentTab: AgentNavTab.home,
          onTabSelected: (tab) => _onTabSelected(context, tab),
          onFabPressed: onFabPressed ?? () {},
        ),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  pad,
                  AppSpacing.md,
                  pad,
                  AppSpacing.xxl,
                ),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: AppResponsive.contentMaxWidthOf(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _SectionHeader(
                            title: 'UNREAD ALERTS',
                            badgeLabel: '3 NEW',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          NotificationTile(
                            title: 'Absent Guards',
                            body:
                                'Guard John Doe and Sarah Smith failed to '
                                'check-in at Sector-7 for the 08:00 shift.',
                            timeLabel: 'Just now',
                            tone: NotificationTone.error,
                            icon: Icons.priority_high_rounded,
                            isUnread: true,
                            onTap: () =>
                                onNotificationTap?.call('absent-guards'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          NotificationTile(
                            title: 'Late Attendance',
                            body:
                                'Michael Scott is 15 minutes late for the '
                                'patrol route at Corporate Plaza.',
                            timeLabel: '12 mins ago',
                            tone: NotificationTone.warning,
                            icon: Icons.schedule_outlined,
                            isUnread: true,
                            onTap: () =>
                                onNotificationTap?.call('late-attendance'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          NotificationTile(
                            title: 'Coverage Reminder',
                            body:
                                'Sector 4 still has unmarked attendance for '
                                'today. Please complete marking soon.',
                            timeLabel: '45 mins ago',
                            tone: NotificationTone.info,
                            icon: Icons.bar_chart_rounded,
                            isUnread: true,
                            onTap: () =>
                                onNotificationTap?.call('coverage-reminder'),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const _SectionHeader(title: 'EARLIER TODAY'),
                          const SizedBox(height: AppSpacing.sm),
                          NotificationTile(
                            title: 'New Guard Added',
                            body:
                                'David Miller has been successfully '
                                'onboarded and assigned to Zone A.',
                            timeLabel: '3 hours ago',
                            tone: NotificationTone.success,
                            icon: Icons.person_add_alt_1_outlined,
                            onTap: () =>
                                onNotificationTap?.call('new-guard-david'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          NotificationTile(
                            title: 'Leave Request',
                            body:
                                'Angela Martin requested emergency leave for '
                                "tomorrow's night shift.",
                            timeLabel: '5 hours ago',
                            tone: NotificationTone.warning,
                            icon: Icons.event_busy_outlined,
                            primaryActionLabel: 'Review',
                            onPrimaryAction: onReviewLeave ?? () {},
                            secondaryActionLabel: 'Dismiss',
                            onSecondaryAction: onDismissLeave ?? () {},
                            onTap: () =>
                                onNotificationTap?.call('leave-request'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          NotificationTile(
                            title: 'New Guard Added',
                            body:
                                'Elena Rodriguez completed documentation '
                                'and is ready for duty.',
                            timeLabel: 'Yesterday, 18:30',
                            tone: NotificationTone.success,
                            icon: Icons.person_add_alt_1_outlined,
                            onTap: () =>
                                onNotificationTap?.call('new-guard-elena'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.badgeLabel,
  });

  final String title;
  final String? badgeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        if (badgeLabel != null)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              badgeLabel!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }
}
