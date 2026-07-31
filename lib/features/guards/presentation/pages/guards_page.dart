import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/personnel_card.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/personnel_filter_bar.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:adithya_security_services/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class _PersonnelItem {
  const _PersonnelItem({
    required this.name,
    required this.guardId,
    required this.location,
    required this.shiftLabel,
    required this.status,
    this.extraHoursHr,
    this.extraHoursMin,
  });

  final String name;
  final String guardId;
  final String location;
  final String shiftLabel;
  final PersonnelStatus status;
  final String? extraHoursHr;
  final String? extraHoursMin;

  bool get hasExtraHours =>
      (extraHoursHr != null && extraHoursHr!.trim().isNotEmpty) ||
      (extraHoursMin != null && extraHoursMin!.trim().isNotEmpty) ||
      status == PersonnelStatus.extraHours;
}

/// Guards / Personnel Directory screen — UI only (no Bloc / API).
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
  });

  final VoidCallback? onFabPressed;
  final ValueChanged<String>? onViewProfile;
  final ValueChanged<String>? onCall;
  final ValueChanged<String>? onEdit;
  final ValueChanged<String>? onDelete;
  final VoidCallback? onNavReports;
  final VoidCallback? onNavProfile;

  @override
  State<GuardsPage> createState() => _GuardsPageState();
}

class _GuardsPageState extends State<GuardsPage> {
  final TextEditingController _searchController = TextEditingController();
  PersonnelFilter _filter = PersonnelFilter.all;

  static const _directory = <_PersonnelItem>[
    _PersonnelItem(
      name: 'Michael Smith',
      guardId: 'GS-102',
      location: 'West Gate',
      shiftLabel: 'Night Shift',
      status: PersonnelStatus.present,
      extraHoursHr: '01',
      extraHoursMin: '30',
    ),
    _PersonnelItem(
      name: 'Sarah Jenkins',
      guardId: 'GS-088',
      location: 'Lobby A',
      shiftLabel: 'Night Shift',
      status: PersonnelStatus.extraHours,
    ),
    _PersonnelItem(
      name: 'David Chen',
      guardId: 'GS-110',
      location: 'South Perimeter',
      shiftLabel: 'Night Shift',
      status: PersonnelStatus.absent,
    ),
    _PersonnelItem(
      name: 'Elena Rodriguez',
      guardId: 'GS-112',
      location: 'East Wing',
      shiftLabel: 'Day Shift',
      status: PersonnelStatus.present,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_PersonnelItem> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return _directory.where((item) {
      final matchesFilter = switch (_filter) {
        PersonnelFilter.all => true,
        PersonnelFilter.present => item.status == PersonnelStatus.present ||
            item.status == PersonnelStatus.extraHours,
        PersonnelFilter.absent => item.status == PersonnelStatus.absent,
        PersonnelFilter.extraHours => item.hasExtraHours,
      };
      if (!matchesFilter) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return item.name.toLowerCase().contains(query) ||
          item.guardId.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query);
    }).toList();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = AppResponsive.pagePaddingOf(context);
    final items = _filtered;
    final pillRadius = BorderRadius.circular(AppRadius.full);
    final pillBorder = OutlineInputBorder(
      borderRadius: pillRadius,
      borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
    );
    final pillFocusedBorder = OutlineInputBorder(
      borderRadius: pillRadius,
      borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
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
                            onChanged: (_) => setState(() {}),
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
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          'No personnel found',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding:
                            EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.xxl),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth:
                                    AppResponsive.contentMaxWidthOf(context),
                              ),
                              child: PersonnelCard(
                                name: item.name,
                                guardId: item.guardId,
                                location: item.location,
                                shiftLabel: item.shiftLabel,
                                status: item.status,
                                extraHoursHr: item.extraHoursHr,
                                extraHoursMin: item.extraHoursMin,
                                onCall: () =>
                                    widget.onCall?.call(item.guardId),
                                onEdit: () =>
                                    widget.onEdit?.call(item.guardId),
                                onDelete: () =>
                                    widget.onDelete?.call(item.guardId),
                                onViewProfile: () =>
                                    widget.onViewProfile?.call(item.guardId),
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
