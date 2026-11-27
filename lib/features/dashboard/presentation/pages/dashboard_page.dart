import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_event.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_state.dart';
import 'package:adithya_security_services/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:adithya_security_services/features/companies/presentation/contracts/company_navigation_contract.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/company_summary_tile.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/kpi_stat_card.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/quick_action_tile.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/todays_attendance_card.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:adithya_security_services/shared/widgets/empty_view.dart';
import 'package:adithya_security_services/shared/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Agent home dashboard bound to [DashboardBloc].
class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.onNotifications,
    this.onMarkAttendance,
    this.onViewAllGuards,
    this.onAssignSite,
    this.onSeeAllCompanies,
    this.onViewCompany,
    this.onFabPressed,
    this.onNavGuards,
    this.onNavReports,
    this.onNavProfile,
    this.dashboardBloc,
    this.appUpdateBloc,
  });

  final VoidCallback? onNotifications;
  final VoidCallback? onMarkAttendance;
  final VoidCallback? onViewAllGuards;
  final VoidCallback? onAssignSite;
  final VoidCallback? onSeeAllCompanies;
  final OnCompanySelected? onViewCompany;
  final VoidCallback? onFabPressed;
  final VoidCallback? onNavGuards;
  final VoidCallback? onNavReports;
  final VoidCallback? onNavProfile;
  final DashboardBloc? dashboardBloc;

  /// Optional override for tests; production resolves via GetIt.
  final AppUpdateBloc? appUpdateBloc;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  AgentNavTab _tab = AgentNavTab.home;
  late final DashboardBloc _bloc;
  late final bool _ownsBloc;
  late final AppUpdateBloc _appUpdateBloc;
  late final bool _ownsAppUpdateBloc;
  bool _didShowUpdateDialog = false;
  DateTime? _lastBackPressAt;

  static const _exitConfirmWindow = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.dashboardBloc == null;
    _bloc = widget.dashboardBloc ?? getIt<DashboardBloc>();
    _ownsAppUpdateBloc = widget.appUpdateBloc == null;
    _appUpdateBloc = widget.appUpdateBloc ?? getIt<AppUpdateBloc>();
    _bloc.add(const DashboardRequested());
    _appUpdateBloc.add(const AppUpdateCheckRequested());
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      _bloc.close();
    }
    if (_ownsAppUpdateBloc) {
      _appUpdateBloc.close();
    }
    super.dispose();
  }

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

  void _onPopInvoked(bool didPop, Object? result) {
    if (didPop) {
      return;
    }
    final now = DateTime.now();
    final last = _lastBackPressAt;
    if (last != null && now.difference(last) <= _exitConfirmWindow) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPressAt = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit'),
          duration: _exitConfirmWindow,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onPopInvoked,
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _bloc),
          BlocProvider.value(value: _appUpdateBloc),
        ],
        child: BlocListener<AppUpdateBloc, AppUpdateState>(
          listener: (context, state) {
            if (state is! AppUpdateAvailable || _didShowUpdateDialog) {
              return;
            }
            _didShowUpdateDialog = true;
            showAppUpdateDialog(context, prompt: state.prompt);
          },
          child: AnnotatedRegion<SystemUiOverlayStyle>(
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
                child: BlocBuilder<DashboardBloc, DashboardState>(
                  builder: (context, state) {
                    return switch (state) {
                      DashboardInitial() || DashboardLoading() => const Center(
                          child: AppLoader(message: 'Loading dashboard...'),
                        ),
                      DashboardFailure(:final message) => ErrorView(
                          message: message,
                          onRetry: () =>
                              _bloc.add(const DashboardRequested()),
                        ),
                      DashboardEmpty() => EmptyView(
                          title: 'No dashboard data',
                          message:
                              'No assigned companies or employees were found for today.',
                          actionLabel: 'Refresh',
                          onAction: () =>
                              _bloc.add(const DashboardRefreshed()),
                        ),
                      DashboardLoaded(:final snapshot) => _DashboardBody(
                          snapshot: snapshot,
                          onNotifications: widget.onNotifications ?? () {},
                          onMarkAttendance: widget.onMarkAttendance ?? () {},
                          onViewAllGuards: widget.onViewAllGuards ?? () {},
                          onAssignSite: widget.onAssignSite ?? () {},
                          onSeeAllCompanies: widget.onSeeAllCompanies ??
                              widget.onViewAllGuards ??
                              () {},
                          onViewCompany: widget.onViewCompany ?? (_) {},
                          onRefresh: () async {
                            _bloc.add(const DashboardRefreshed());
                            await _bloc.stream.firstWhere(
                              (next) =>
                                  next is! DashboardLoaded ||
                                  !next.isRefreshing,
                            );
                          },
                        ),
                    };
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.snapshot,
    required this.onNotifications,
    required this.onMarkAttendance,
    required this.onViewAllGuards,
    required this.onAssignSite,
    required this.onSeeAllCompanies,
    required this.onViewCompany,
    required this.onRefresh,
  });

  final DashboardSnapshot snapshot;
  final VoidCallback onNotifications;
  final VoidCallback onMarkAttendance;
  final VoidCallback onViewAllGuards;
  final VoidCallback onAssignSite;
  final VoidCallback onSeeAllCompanies;
  final OnCompanySelected onViewCompany;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final agent = snapshot.agent;
    final agentName = agent.name.trim().isEmpty ? '—' : agent.name.trim();

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppResponsive.pagePaddingOf(context),
          ),
          child: DashboardHeader(
            greeting: '${_greetingPrefix()}, Agent',
            roleLabel: agentName,
            agentId: 'AG-${agent.id}',
            onNotifications: onNotifications,
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final pad = AppResponsive.pagePaddingOf(context);
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                          _KpiGrid(stats: snapshot.stats),
                          if (snapshot.companySummary.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.lg),
                            TodaysAttendanceCard(
                              labels: snapshot.companySummary
                                  .map(_shortCompanyLabel)
                                  .toList(),
                              values: snapshot.companySummary
                                  .map((item) => item.present.toDouble())
                                  .toList(),
                              periodLabel: snapshot.date,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Quick Actions',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _QuickActionsRow(
                            onMarkAttendance: onMarkAttendance,
                            onViewAllGuards: onViewAllGuards,
                            onAssignSite: onAssignSite,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "Today's Companies",
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: onSeeAllCompanies,
                                child: Text(
                                  'See All',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: AppSemanticColors.of(context).info,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          _TodaysCompaniesList(
                            companies: snapshot.companySummary,
                            onViewCompany: onViewCompany,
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
      ],
    );
  }

  static String _greetingPrefix() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    }
    if (hour < 17) {
      return 'Good Afternoon';
    }
    return 'Good Evening';
  }

  static String _shortCompanyLabel(CompanySummary item) {
    final raw = item.companyName.trim();
    if (raw.length <= 10) {
      return raw;
    }
    return '${raw.substring(0, 9)}…';
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);
    final cardHeight = AppResponsive.isCompact(context) ? 118.0 : 128.0;
    final total = stats.totalEmployees;
    final presentPct =
        total == 0 ? '0%' : '${((stats.presentToday / total) * 100).round()}%';
    final absentPct = total == 0
        ? '0%'
        : '${((stats.absentToday / total) * 100).toStringAsFixed(1)}%';
    final notMarkedPct = total == 0
        ? '0%'
        : '${((stats.notMarkedToday / total) * 100).toStringAsFixed(1)}%';

    final cards = <Widget>[
      KpiStatCard(
        title: 'Total Guards',
        value: '${stats.totalEmployees}',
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
        title: 'Present',
        value: '${stats.presentToday}',
        backgroundColor: semantic.successContainer,
        borderColor: semantic.success.withOpacity(0.28),
        valueColor: semantic.success,
        trailing: KpiBadge(
          label: presentPct,
          backgroundColor: semantic.success.withOpacity(0.16),
          foregroundColor: semantic.onSuccessContainer,
        ),
        onTap: () {},
      ),
      KpiStatCard(
        title: 'Absent',
        value: '${stats.absentToday}',
        backgroundColor: theme.colorScheme.errorContainer,
        borderColor: theme.colorScheme.error.withOpacity(0.28),
        valueColor: theme.colorScheme.error,
        trailing: KpiBadge(
          label: absentPct,
          backgroundColor: theme.colorScheme.error.withOpacity(0.14),
          foregroundColor: theme.colorScheme.onErrorContainer,
        ),
        onTap: () {},
      ),
      KpiStatCard(
        title: 'Not Marked',
        value: '${stats.notMarkedToday}',
        backgroundColor: semantic.warningContainer,
        borderColor: semantic.warning.withOpacity(0.28),
        valueColor: semantic.warning,
        trailing: KpiBadge(
          label: notMarkedPct,
          backgroundColor: semantic.warning.withOpacity(0.16),
          foregroundColor: semantic.onWarningContainer,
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
        onTap: onViewAllGuards,
      ),
      QuickActionTile(
        label: 'View All Guards',
        icon: Icons.manage_accounts_outlined,
        onTap: onViewAllGuards,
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

class _TodaysCompaniesList extends StatelessWidget {
  const _TodaysCompaniesList({
    required this.companies,
    required this.onViewCompany,
  });

  final List<CompanySummary> companies;
  final OnCompanySelected onViewCompany;

  @override
  Widget build(BuildContext context) {
    if (companies.isEmpty) {
      return const EmptyView(
        message: 'No companies assigned for today.',
      );
    }

    return Column(
      children: [
        for (var i = 0; i < companies.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          CompanySummaryTile(
            summary: companies[i],
            onTap: () => onViewCompany(companies[i].companyId),
          ),
        ],
        const SizedBox(height: AppDimensions.iconMd),
      ],
    );
  }
}
