import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/reports/presentation/widgets/extra_hours_trend_card.dart';
import 'package:adithya_security_services/features/reports/presentation/widgets/leaves_distribution_card.dart';
import 'package:adithya_security_services/features/reports/presentation/widgets/reports_kpi_section.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Reports / analytics screen — UI only (no Bloc / API).
class ReportsPage extends StatelessWidget {
  const ReportsPage({
    super.key,
    this.onPeriodTap,
    this.onFabPressed,
    this.onNavProfile,
  });

  final VoidCallback? onPeriodTap;
  final VoidCallback? onFabPressed;
  final VoidCallback? onNavProfile;

  void _onTabSelected(BuildContext context, AgentNavTab tab) {
    switch (tab) {
      case AgentNavTab.home:
        context.go(AppRoutes.dashboard);
      case AgentNavTab.guards:
        context.go(AppRoutes.guards);
      case AgentNavTab.reports:
        break;
      case AgentNavTab.profile:
        onNavProfile?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = AppResponsive.pagePaddingOf(context);

    final leaveSlices = [
      LeaveSlice(
        label: 'Sick Leave',
        count: 7,
        fraction: 0.60,
        color: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.secondaryContainer,
      ),
      LeaveSlice(
        label: 'Emergency',
        count: 3,
        fraction: 0.25,
        color: theme.colorScheme.inverseSurface,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
      ),
      LeaveSlice(
        label: 'Other',
        count: 2,
        fraction: 0.15,
        color: theme.colorScheme.onSurfaceVariant,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: AppScaffold(
        backgroundColor: theme.colorScheme.surface,
        bottomNavigationBar: AgentBottomNav(
          currentTab: AgentNavTab.reports,
          onTabSelected: (tab) => _onTabSelected(context, tab),
          onFabPressed: onFabPressed ?? () {},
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
                        const ReportsKpiSection(),
                        const SizedBox(height: AppSpacing.md),
                        ExtraHoursTrendCard(
                          values: const [3, 5, 4, 7, 5.5, 8, 6],
                          startLabel: '12 May',
                          endLabel: '18 May',
                          onPeriodTap: onPeriodTap ?? () {},
                        ),
                        const SizedBox(height: AppSpacing.md),
                        LeavesDistributionCard(
                          total: 12,
                          slices: leaveSlices,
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
