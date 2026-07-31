import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_contact_info_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_operational_info_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_performance_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_profile_header.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Guard profile detail screen — UI only (no Bloc / API).
class GuardProfilePage extends StatelessWidget {
  const GuardProfilePage({
    super.key,
    this.guardId = 'GS-102',
    this.onCall,
    this.onMessage,
    this.onEditContact,
    this.onFabPressed,
    this.onNavReports,
    this.onNavProfile,
  });

  final String guardId;
  final VoidCallback? onCall;
  final VoidCallback? onMessage;
  final VoidCallback? onEditContact;
  final VoidCallback? onFabPressed;
  final VoidCallback? onNavReports;
  final VoidCallback? onNavProfile;

  void _onTabSelected(BuildContext context, AgentNavTab tab) {
    switch (tab) {
      case AgentNavTab.home:
        context.go(AppRoutes.dashboard);
      case AgentNavTab.guards:
        context.go(AppRoutes.guards);
      case AgentNavTab.reports:
        onNavReports?.call();
      case AgentNavTab.profile:
        onNavProfile?.call();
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
          currentTab: AgentNavTab.guards,
          onTabSelected: (tab) => _onTabSelected(context, tab),
          onFabPressed: onFabPressed ?? () {},
        ),
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(pad, AppSpacing.md, pad, AppSpacing.xxl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: AppResponsive.contentMaxWidthOf(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GuardProfileHeader(
                          name: 'Michael Smith',
                          guardId: guardId,
                          role: 'Guard',
                          onCall: onCall ?? () {},
                          onMessage: onMessage ?? () {},
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        GuardContactInfoCard(
                          phone: '+1 (555) 012-3456',
                          email: 'michaelsmith@secureguard.com',
                          address:
                              '821 Skyline View, Apt 4B, Emerald City, EC 90210',
                          onEdit: onEditContact ?? () {},
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const GuardOperationalInfoCard(
                          currentSite: 'West Gate',
                          agentName: 'John',
                          shiftType: 'Night Guard (22:00 - 06:00)',
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const GuardPerformanceCard(
                          attendanceRate: '98%',
                          attendanceDelta: '+2%',
                          workingDays: '240',
                          absentDays: '2',
                          lateArrivals: '4',
                          extraHours: '18H',
                          incidentLabels: [
                            'JAN',
                            'FEB',
                            'MAR',
                            'APR',
                            'MAY',
                            'JUN',
                          ],
                          incidentValues: [4, 5, 6, 9, 5, 7],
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
