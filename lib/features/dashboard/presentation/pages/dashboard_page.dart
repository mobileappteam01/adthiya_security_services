import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/kpi_stat_card.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/quick_action_tile.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/team_member_tile.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/weekly_attendance_card.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Agent home dashboard — UI only (no Bloc / API).
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.onNotifications,
    this.onMarkAttendance,
    this.onViewAllGuards,
    this.onAssignSite,
    this.onSeeAllTeam,
    this.onFabPressed,
    this.onNavGuards,
    this.onNavReports,
    this.onNavProfile,
  });

  final VoidCallback? onNotifications;
  final VoidCallback? onMarkAttendance;
  final VoidCallback? onViewAllGuards;
  final VoidCallback? onAssignSite;
  final VoidCallback? onSeeAllTeam;
  final VoidCallback? onFabPressed;
  final VoidCallback? onNavGuards;
  final VoidCallback? onNavReports;
  final VoidCallback? onNavProfile;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  AgentNavTab _tab = AgentNavTab.home;

  void _onTabSelected(AgentNavTab tab) {
    setState(() => _tab = tab);
    switch (tab) {
      case AgentNavTab.home:
        break;
      case AgentNavTab.guards:
        widget.onNavGuards?.call();
      case AgentNavTab.reports:
        widget.onNavReports?.call();
      case AgentNavTab.profile:
        widget.onNavProfile?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: AppScaffold(
        backgroundColor: theme.colorScheme.surface,
        bottomNavigationBar: AgentBottomNav(
          currentTab: _tab,
          onTabSelected: _onTabSelected,
          onFabPressed: widget.onFabPressed ?? () {},
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppResponsive.pagePaddingOf(context),
                ),
                child: DashboardHeader(
                  greeting: 'Good Morning, John',
                  roleLabel: 'Agent',
                  agentId: 'AG-8821',
                  onNotifications: widget.onNotifications ?? () {},
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final pad = AppResponsive.pagePaddingOf(context);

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
                            maxWidth:
                                AppResponsive.contentMaxWidthOf(context),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _KpiGrid(),
                              const SizedBox(height: AppSpacing.lg),
                              WeeklyAttendanceCard(
                                labels: const [
                                  'Mon',
                                  'Tue',
                                  'Wed',
                                  'Thu',
                                  'Fri',
                                  'Sat',
                                  'Sun',
                                ],
                                values: const [
                                  28,
                                  34,
                                  30,
                                  40,
                                  36,
                                  38,
                                  32,
                                ],
                                onPeriodTap: () {},
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                'Quick Actions',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _QuickActionsRow(
                                onMarkAttendance:
                                    widget.onMarkAttendance ?? () {},
                                onViewAllGuards:
                                    widget.onViewAllGuards ?? () {},
                                onAssignSite: widget.onAssignSite ?? () {},
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Today's Team",
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: widget.onSeeAllTeam ?? () {},
                                    child: Text(
                                      'See All',
                                      style:
                                          theme.textTheme.labelLarge?.copyWith(
                                        color: AppSemanticColors.of(context)
                                            .info,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              const _TodaysTeamList(),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);
    final cardHeight = AppResponsive.isCompact(context) ? 118.0 : 128.0;

    final cards = <Widget>[
      KpiStatCard(
        title: 'Total Guards',
        value: '42',
        backgroundColor: semantic.infoContainer,
        borderColor: semantic.info.withOpacity(0.28),
        valueColor: semantic.info,
        trailing: KpiIconMark(
          icon: Icons.groups_outlined,
          color: semantic.info,
        ),
        onTap: () {},
      ),
      KpiStatCard(
        title: 'Present Today',
        value: '38',
        backgroundColor: semantic.successContainer,
        borderColor: semantic.success.withOpacity(0.28),
        valueColor: semantic.success,
        trailing: KpiBadge(
          label: '90%',
          backgroundColor: semantic.success.withOpacity(0.16),
          foregroundColor: semantic.onSuccessContainer,
        ),
        onTap: () {},
      ),
      KpiStatCard(
        title: 'Absent Today',
        value: '2',
        backgroundColor: theme.colorScheme.errorContainer,
        borderColor: theme.colorScheme.error.withOpacity(0.28),
        valueColor: theme.colorScheme.error,
        trailing: KpiBadge(
          label: '2.5%',
          backgroundColor: theme.colorScheme.error.withOpacity(0.14),
          foregroundColor: theme.colorScheme.onErrorContainer,
        ),
        onTap: () {},
      ),
      KpiStatCard(
        title: 'Extra Hours',
        value: '01:30',
        backgroundColor: semantic.infoContainer.withOpacity(0.7),
        borderColor: semantic.info.withOpacity(0.22),
        valueColor: semantic.info,
        trailing: KpiIconMark(
          icon: Icons.schedule_rounded,
          color: semantic.info,
        ),
        onTap: () {},
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        mainAxisExtent: cardHeight,
      ),
      itemBuilder: (context, index) => cards[index],
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onMarkAttendance,
    required this.onViewAllGuards,
    required this.onAssignSite,
  });

  final VoidCallback onMarkAttendance;
  final VoidCallback onViewAllGuards;
  final VoidCallback onAssignSite;

  @override
  Widget build(BuildContext context) {
    final children = [
      QuickActionTile(
        label: 'Mark Attendance',
        icon: Icons.person_add_alt_1_rounded,
        onTap: onMarkAttendance,
      ),
      QuickActionTile(
        label: 'View All Guards',
        icon: Icons.manage_accounts_outlined,
        onTap: onViewAllGuards,
      ),
      QuickActionTile(
        label: 'Assign Site',
        icon: Icons.add_location_alt_outlined,
        onTap: onAssignSite,
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: SizedBox(
              height: AppResponsive.isCompact(context) ? 128 : 140,
              child: children[i],
            ),
          ),
        ],
      ],
    );
  }
}

class _TodaysTeamList extends StatelessWidget {
  const _TodaysTeamList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        TeamMemberTile(
          name: 'Michael Smith',
          subtitle: 'GS-102 • West Gate',
          status: TeamMemberStatus.present,
          onCall: _noop,
          onView: _noop,
        ),
        SizedBox(height: AppSpacing.sm),
        TeamMemberTile(
          name: 'Sarah Jenkins',
          subtitle: 'GS-088 • Lobby',
          status: TeamMemberStatus.present,
          onCall: _noop,
          onView: _noop,
        ),
        SizedBox(height: AppSpacing.sm),
        TeamMemberTile(
          name: 'David Chen',
          subtitle: 'GS-045 • Parking',
          status: TeamMemberStatus.absent,
          onCall: _noop,
          onView: _noop,
          viewEnabled: false,
        ),
        SizedBox(height: AppDimensions.iconMd),
      ],
    );
  }
}

void _noop() {}
