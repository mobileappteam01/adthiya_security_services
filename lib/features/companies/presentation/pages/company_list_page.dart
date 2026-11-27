import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/companies/domain/entities/company_directory_item.dart';
import 'package:adithya_security_services/features/companies/domain/usecases/get_company_directory_use_case.dart';
import 'package:adithya_security_services/features/companies/presentation/bloc/company_list_bloc.dart';
import 'package:adithya_security_services/features/companies/presentation/contracts/company_navigation_contract.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/company_summary_tile.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/get_guards_use_case.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:adithya_security_services/shared/widgets/empty_view.dart';
import 'package:adithya_security_services/shared/widgets/error_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Guards-tab entry: lists companies derived from assigned employees.
class CompanyListPage extends StatefulWidget {
  const CompanyListPage({
    super.key,
    this.onCompanySelected,
    this.onFabPressed,
    this.onNavReports,
    this.onNavProfile,
    this.companyListBloc,
  });

  final OnCompanySelected? onCompanySelected;
  final VoidCallback? onFabPressed;
  final VoidCallback? onNavReports;
  final VoidCallback? onNavProfile;
  final CompanyListBloc? companyListBloc;

  @override
  State<CompanyListPage> createState() => _CompanyListPageState();
}

class _CompanyListPageState extends State<CompanyListPage> {
  late final CompanyListBloc _bloc;
  late final bool _ownsBloc;

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.companyListBloc == null;
    _bloc = widget.companyListBloc ??
        CompanyListBloc(
          GetCompanyDirectoryUseCase(getIt<GetGuardsUseCase>()),
        );
    _bloc.add(const CompanyListRequested());
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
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

  void _onCompanyTap(CompanyDirectoryItem company) {
    final callback = widget.onCompanySelected;
    if (callback != null) {
      callback(company.companyId);
      return;
    }
    context.push(
      AppRoutes.companyGuardsPath(
        company.companyId,
        companyName: company.companyName,
      ),
    );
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
                          Text(
                            'Companies',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Select a company to manage assigned guards.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: BlocBuilder<CompanyListBloc, CompanyListState>(
                    builder: (context, state) {
                      return switch (state) {
                        CompanyListInitial() ||
                        CompanyListLoading() =>
                          const Center(
                            child: AppLoader(message: 'Loading companies...'),
                          ),
                        CompanyListFailure(:final message) => ErrorView(
                            message: message,
                            onRetry: () =>
                                _bloc.add(const CompanyListRequested()),
                          ),
                        CompanyListEmpty() => EmptyView(
                            title: 'No companies',
                            message:
                                'No assigned companies were found for this agent.',
                            actionLabel: 'Refresh',
                            onAction: () =>
                                _bloc.add(const CompanyListRefreshed()),
                          ),
                        CompanyListLoaded(:final companies) =>
                          RefreshIndicator(
                            onRefresh: () async {
                              _bloc.add(const CompanyListRefreshed());
                              await _bloc.stream.firstWhere(
                                (next) =>
                                    next is! CompanyListLoaded ||
                                    !next.isRefreshing,
                              );
                            },
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                pad,
                                AppSpacing.sm,
                                pad,
                                AppSpacing.xxl,
                              ),
                              itemCount: companies.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: AppSpacing.sm),
                              itemBuilder: (context, index) {
                                final company = companies[index];
                                return Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          AppResponsive.contentMaxWidthOf(
                                        context,
                                      ),
                                    ),
                                    child: CompanySummaryTile(
                                      summary: CompanySummary(
                                        companyId: company.companyId,
                                        companyName: company.companyName,
                                        totalEmployees: company.guardCount,
                                        present: company.presentCount,
                                        absent: company.absentCount,
                                        notMarked: company.notMarkedCount,
                                      ),
                                      onTap: () => _onCompanyTap(company),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
