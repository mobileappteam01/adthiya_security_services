import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guard_profile_bloc.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guard_profile_event.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guard_profile_state.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_contact_info_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_operational_info_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_performance_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/guard_profile_header.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:adithya_security_services/shared/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Guard profile detail screen bound to [GuardProfileBloc].
class GuardProfilePage extends StatefulWidget {
  const GuardProfilePage({
    super.key,
    this.guardId = '0',
    this.onCall,
    this.onMessage,
    this.onEditContact,
    this.onFabPressed,
    this.onNavReports,
    this.onNavProfile,
    this.guardProfileBloc,
  });

  final String guardId;
  final VoidCallback? onCall;
  final VoidCallback? onMessage;
  final VoidCallback? onEditContact;
  final VoidCallback? onFabPressed;
  final VoidCallback? onNavReports;
  final VoidCallback? onNavProfile;
  final GuardProfileBloc? guardProfileBloc;

  @override
  State<GuardProfilePage> createState() => _GuardProfilePageState();
}

class _GuardProfilePageState extends State<GuardProfilePage> {
  late final GuardProfileBloc _bloc;
  late final bool _ownsBloc;
  late final int _employeeId;

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.guardProfileBloc == null;
    _bloc = widget.guardProfileBloc ?? getIt<GuardProfileBloc>();
    _employeeId = int.tryParse(widget.guardId) ?? 0;
    if (_employeeId > 0) {
      _bloc.add(GuardProfileRequested(_employeeId));
    }
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
  }

  void _onTabSelected(BuildContext context, AgentNavTab tab) {
    switch (tab) {
      case AgentNavTab.home:
        context.go(AppRoutes.dashboard);
      case AgentNavTab.guards:
        context.go(AppRoutes.guards);
      case AgentNavTab.reports:
        widget.onNavReports?.call();
      case AgentNavTab.profile:
        widget.onNavProfile?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = AppResponsive.pagePaddingOf(context);

    return BlocProvider.value(
      value: _bloc,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: theme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: AppScaffold(
          backgroundColor: theme.colorScheme.surface,
          bottomNavigationBar: AgentBottomNav(
            currentTab: AgentNavTab.guards,
            onTabSelected: (tab) => _onTabSelected(context, tab),
            onFabPressed: widget.onFabPressed ?? () {},
          ),
          body: SafeArea(
            bottom: false,
            child: _employeeId <= 0
                ? ErrorView(
                    message: 'Invalid employee id: ${widget.guardId}',
                    onRetry: () => context.go(AppRoutes.guards),
                    retryLabel: 'Back to Guards',
                  )
                : BlocBuilder<GuardProfileBloc, GuardProfileState>(
                    builder: (context, state) {
                      return switch (state) {
                        GuardProfileInitial() ||
                        GuardProfileLoading() =>
                          const Center(
                            child: AppLoader(message: 'Loading profile...'),
                          ),
                        GuardProfileFailure(:final message) => ErrorView(
                            message: message,
                            onRetry: () => _bloc.add(
                              GuardProfileRequested(_employeeId),
                            ),
                          ),
                        GuardProfileLoaded(:final detail) =>
                          RefreshIndicator(
                            onRefresh: () async {
                              _bloc.add(const GuardProfileRefreshed());
                              await _bloc.stream.firstWhere(
                                (next) => next is! GuardProfileLoading,
                              );
                            },
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return SingleChildScrollView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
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
                                            AppResponsive.contentMaxWidthOf(
                                          context,
                                        ),
                                      ),
                                      child: _ProfileContent(
                                        detail: detail,
                                        onCall: widget.onCall ?? () {},
                                        onMessage: widget.onMessage ?? () {},
                                        onEditContact:
                                            widget.onEditContact ?? () {},
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      };
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.detail,
    required this.onCall,
    required this.onMessage,
    required this.onEditContact,
  });

  final GuardEmployeeDetail detail;
  final VoidCallback onCall;
  final VoidCallback onMessage;
  final VoidCallback onEditContact;

  @override
  Widget build(BuildContext context) {
    final present = detail.presentDays;
    final absent = detail.absentDays;
    final total = detail.attendance.length;
    final rate = detail.attendanceRatePercent;
    final chart = _attendanceChart(detail.attendance);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuardProfileHeader(
          name: detail.name,
          guardId: detail.id.toString(),
          role: 'Guard',
          avatarUrl: detail.photoUrl,
          onCall: onCall,
          onMessage: onMessage,
        ),
        const SizedBox(height: AppSpacing.lg),
        GuardContactInfoCard(
          phone: detail.mobile,
          email: '—',
          address: detail.address ?? '—',
          onEdit: onEditContact,
        ),
        const SizedBox(height: AppSpacing.lg),
        GuardOperationalInfoCard(
          currentSite: detail.workLocation,
          agentName: '—',
          shiftType:
              'Daily ₹${detail.dailySalary.toStringAsFixed(0)} • OT ₹${detail.extraHourRate.toStringAsFixed(0)}/hr',
        ),
        const SizedBox(height: AppSpacing.lg),
        GuardPerformanceCard(
          attendanceRate: '${rate.round()}%',
          attendanceDelta: total == 0 ? '0d' : '${total}d',
          workingDays: '$present',
          absentDays: '$absent',
          lateArrivals: '0',
          extraHours: '—',
          incidentLabels: chart.$1,
          incidentValues: chart.$2,
          incidentPeriodLabel: 'Last 30 Days',
        ),
      ],
    );
  }

  static (List<String>, List<double>) _attendanceChart(
    List<GuardAttendanceRecord> attendance,
  ) {
    if (attendance.isEmpty) {
      return (const <String>[], const <double>[]);
    }

    final newestFirst = attendance.take(6).toList();
    final chronological = newestFirst.reversed.toList();
    final labels = <String>[];
    final values = <double>[];

    for (final day in chronological) {
      final parts = day.date.split('-');
      labels.add(parts.length == 3 ? '${parts[1]}/${parts[2]}' : day.date);
      values.add(
        day.status == GuardAttendanceDayStatus.present ? 1 : 0,
      );
    }

    return (labels, values);
  }
}
