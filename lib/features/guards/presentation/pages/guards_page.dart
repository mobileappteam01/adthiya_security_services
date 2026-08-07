import 'dart:async';

import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_bloc.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_event.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_state.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/attendance_shift_selector.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/personnel_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/personnel_filter_bar.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:adithya_security_services/shared/widgets/app_text_field.dart';
import 'package:adithya_security_services/shared/widgets/empty_view.dart';
import 'package:adithya_security_services/shared/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Guards / Personnel Directory — bound to [GuardsBloc].
class GuardsPage extends StatefulWidget {
  const GuardsPage({
    super.key,
    this.onFabPressed,
    this.onViewProfile,
    this.onCall,
    this.onEdit,
    this.onDelete,
    this.onNavReports,
    this.onNavProfile,
    this.guardsBloc,
  });

  final VoidCallback? onFabPressed;
  final ValueChanged<String>? onViewProfile;
  final ValueChanged<String>? onCall;
  final ValueChanged<String>? onEdit;
  final ValueChanged<String>? onDelete;
  final VoidCallback? onNavReports;
  final VoidCallback? onNavProfile;

  /// Optional override for tests; production resolves via GetIt.
  final GuardsBloc? guardsBloc;

  @override
  State<GuardsPage> createState() => _GuardsPageState();
}

class _GuardsPageState extends State<GuardsPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  PersonnelFilter _filter = PersonnelFilter.all;
  late final GuardsBloc _guardsBloc;
  late final bool _ownsBloc;

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.guardsBloc == null;
    _guardsBloc = widget.guardsBloc ?? getIt<GuardsBloc>();
    _guardsBloc.add(const GuardsListRequested());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    if (_ownsBloc) {
      _guardsBloc.close();
    }
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _guardsBloc.add(const GuardsListLoadMoreRequested());
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _guardsBloc.add(GuardsSearchChanged(value));
    });
  }

  void _onTabSelected(AgentNavTab tab) {
    switch (tab) {
      case AgentNavTab.home:
        context.go(AppRoutes.dashboard);
      case AgentNavTab.guards:
        break;
      case AgentNavTab.reports:
        widget.onNavReports?.call();
      case AgentNavTab.profile:
        widget.onNavProfile?.call();
    }
  }

  List<int> _filteredIds(List<GuardEmployee> employees) {
    return employees
        .where((employee) {
          return switch (_filter) {
            PersonnelFilter.all => true,
            PersonnelFilter.present =>
              employee.attendanceStatus == GuardAttendanceStatus.present ||
                  employee.hasOvertime,
            PersonnelFilter.absent =>
              employee.attendanceStatus == GuardAttendanceStatus.absent,
            PersonnelFilter.extraHours => employee.hasOvertime,
          };
        })
        .map((e) => e.id)
        .toList();
  }

  bool _listShellChanged(GuardsState previous, GuardsState current) {
    if (previous.runtimeType != current.runtimeType) {
      return true;
    }
    if (previous is GuardsLoaded && current is GuardsLoaded) {
      if (previous.isLoadingMore != current.isLoadingMore ||
          previous.isRefreshing != current.isRefreshing ||
          previous.hasMore != current.hasMore ||
          previous.searchQuery != current.searchQuery ||
          previous.employees.length != current.employees.length) {
        return true;
      }
      for (var i = 0; i < previous.employees.length; i++) {
        if (previous.employees[i].id != current.employees[i].id) {
          return true;
        }
      }
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = AppResponsive.pagePaddingOf(context);
    final pillRadius = BorderRadius.circular(AppRadius.full);
    final pillBorder = OutlineInputBorder(
      borderRadius: pillRadius,
      borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
    );
    final pillFocusedBorder = OutlineInputBorder(
      borderRadius: pillRadius,
      borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
    );

    return BlocProvider.value(
      value: _guardsBloc,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: theme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: AppScaffold(
          backgroundColor: theme.colorScheme.surfaceContainerLowest,
          bottomNavigationBar: AgentBottomNav(
            currentTab: AgentNavTab.guards,
            onTabSelected: _onTabSelected,
            onFabPressed: widget.onFabPressed ?? () {},
          ),
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, AppSpacing.md, pad, 0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: AppResponsive.contentMaxWidthOf(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Theme(
                            data: theme.copyWith(
                              inputDecorationTheme:
                                  theme.inputDecorationTheme.copyWith(
                                filled: true,
                                fillColor: theme.colorScheme.surface,
                                border: pillBorder,
                                enabledBorder: pillBorder,
                                focusedBorder: pillFocusedBorder,
                              ),
                            ),
                            child: AppTextField(
                              controller: _searchController,
                              hint: 'Search by Name, ID, or Location',
                              prefix: Icon(
                                Icons.search,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              onChanged: _onSearchChanged,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          PersonnelFilterBar(
                            selected: _filter,
                            onSelected: (value) {
                              setState(() => _filter = value);
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Personnel Directory',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: BlocBuilder<GuardsBloc, GuardsState>(
                    buildWhen: _listShellChanged,
                    builder: (context, state) {
                      return switch (state) {
                        GuardsInitial() || GuardsLoading() => const Center(
                            child: AppLoader(message: 'Loading employees...'),
                          ),
                        GuardsFailure(:final message) => ErrorView(
                            message: message,
                            onRetry: () => _guardsBloc.add(
                              GuardsListRequested(
                                search: _searchController.text,
                              ),
                            ),
                          ),
                        GuardsEmpty() => EmptyView(
                            title: 'No employees found',
                            message: _searchController.text.trim().isEmpty
                                ? 'There are no assigned employees yet.'
                                : 'Try a different search or clear filters.',
                            actionLabel: 'Refresh',
                            onAction: () => _guardsBloc.add(
                              GuardsListRefreshed(
                                search: _searchController.text,
                              ),
                            ),
                          ),
                        GuardsLoaded(
                          :final employees,
                          :final hasMore,
                          :final isLoadingMore,
                        ) =>
                          _GuardsListBody(
                            employeeIds: _filteredIds(employees),
                            pad: pad,
                            scrollController: _scrollController,
                            isLoadingMore: isLoadingMore,
                            hasMore: hasMore,
                            onRefresh: () async {
                              _guardsBloc.add(
                                GuardsListRefreshed(
                                  search: _searchController.text,
                                ),
                              );
                              await _guardsBloc.stream.firstWhere(
                                (next) =>
                                    next is! GuardsLoaded ||
                                    !next.isRefreshing,
                              );
                            },
                            onViewProfile: widget.onViewProfile,
                            onCall: widget.onCall,
                            onEdit: widget.onEdit,
                            onDelete: widget.onDelete,
                            onClearFilter: _filter == PersonnelFilter.all
                                ? null
                                : () => setState(
                                      () => _filter = PersonnelFilter.all,
                                    ),
                          ),
                      };
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuardsListBody extends StatelessWidget {
  const _GuardsListBody({
    required this.employeeIds,
    required this.pad,
    required this.scrollController,
    required this.isLoadingMore,
    required this.hasMore,
    required this.onRefresh,
    required this.onViewProfile,
    required this.onCall,
    required this.onEdit,
    required this.onDelete,
    required this.onClearFilter,
  });

  final List<int> employeeIds;
  final double pad;
  final ScrollController scrollController;
  final bool isLoadingMore;
  final bool hasMore;
  final Future<void> Function() onRefresh;
  final ValueChanged<String>? onViewProfile;
  final ValueChanged<String>? onCall;
  final ValueChanged<String>? onEdit;
  final ValueChanged<String>? onDelete;
  final VoidCallback? onClearFilter;

  @override
  Widget build(BuildContext context) {
    if (employeeIds.isEmpty) {
      return EmptyView(
        title: 'No employees in this filter',
        message: 'Try another status filter or clear it to see everyone.',
        actionLabel: onClearFilter == null ? null : 'Clear filter',
        onAction: onClearFilter,
      );
    }

    final itemCount = employeeIds.length + (isLoadingMore || hasMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.xxl),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          if (index >= employeeIds.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Center(child: AppLoader(size: AppLoaderSize.sm)),
            );
          }

          final employeeId = employeeIds[index];
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: AppResponsive.contentMaxWidthOf(context),
              ),
              child: _GuardEmployeeCard(
                employeeId: employeeId,
                onViewProfile: onViewProfile,
                onCall: onCall,
                onEdit: onEdit,
                onDelete: onDelete,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GuardEmployeeCard extends StatelessWidget {
  const _GuardEmployeeCard({
    required this.employeeId,
    required this.onViewProfile,
    required this.onCall,
    required this.onEdit,
    required this.onDelete,
  });

  final int employeeId;
  final ValueChanged<String>? onViewProfile;
  final ValueChanged<String>? onCall;
  final ValueChanged<String>? onEdit;
  final ValueChanged<String>? onDelete;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<GuardsBloc, GuardsState, GuardCardViewData?>(
      selector: (state) {
        if (state is GuardsLoaded) {
          return state.cardFor(employeeId);
        }
        return null;
      },
      builder: (context, card) {
        if (card == null) {
          return const SizedBox.shrink();
        }

        final employee = card.employee;
        final routeId = employee.id.toString();
        final bloc = context.read<GuardsBloc>();
        final attendanceChoice = AttendanceMarkChoiceX.fromAttendance(
          status: card.todayAttendanceStatus,
          shift: card.todayShift,
        );
        final shiftLabel = card.todayShift?.label ?? employee.shiftLabel ?? '—';

        return PersonnelCard(
          key: ValueKey('guard-card-$employeeId'),
          name: employee.name,
          guardId: employee.displayId,
          location: employee.workLocation ?? '—',
          shiftLabel: shiftLabel,
          status: _mapStatus(
            card.todayAttendanceStatus,
            card.todayExtraHours,
          ),
          avatarUrl: employee.photoUrl,
          extraHoursHr: card.todayExtraHoursHoursLabel,
          extraHoursMin: card.todayExtraHoursMinutesLabel,
          hasExtraHoursValue: card.todayExtraHours != null,
          attendanceChoice: attendanceChoice,
          isAttendanceLoading: card.isAttendanceLoading,
          isOvertimeLoading: card.isOvertimeLoading,
          isAttendanceLocked: card.isTodayAttendanceLocked,
          errorMessage: card.errorMessage,
          onAttendanceMarked: (choice) {
            bloc.add(
              GuardsAttendanceMarked(
                employeeId: employeeId,
                status: choice.status,
                shift: choice.shift,
              ),
            );
          },
          onAttendanceLockedTap: () {
            bloc.add(
              GuardsAttendanceMarked(
                employeeId: employeeId,
                status: card.todayAttendanceStatus,
                shift: card.todayShift,
              ),
            );
          },
          onExtraHoursSubmitted: (hours) {
            bloc.add(
              GuardsOvertimeSubmitted(
                employeeId: employeeId,
                hours: hours,
              ),
            );
          },
          onCall: () => onCall?.call(routeId),
          onEdit: () => onEdit?.call(routeId),
          onDelete: () => onDelete?.call(routeId),
          onViewProfile: () => onViewProfile?.call(routeId),
        );
      },
    );
  }

  static PersonnelStatus _mapStatus(
    GuardAttendanceStatus status,
    double? todayExtraHours,
  ) {
    if ((todayExtraHours ?? 0) > 0 &&
        status == GuardAttendanceStatus.present) {
      return PersonnelStatus.extraHours;
    }
    return switch (status) {
      GuardAttendanceStatus.present => PersonnelStatus.present,
      GuardAttendanceStatus.absent || GuardAttendanceStatus.unmarked =>
        PersonnelStatus.absent,
    };
  }
}
