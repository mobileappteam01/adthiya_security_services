import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/edit_guard_form.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Edit Guard screen — UI only (no Bloc / API).
class EditGuardPage extends StatelessWidget {
  const EditGuardPage({
    super.key,
    this.guardId = 'GS-102',
    this.onUpdate,
    this.onCancel,
    this.onChangePhoto,
    this.onDeactivate,
    this.onFabPressed,
    this.onNavReports,
    this.onNavProfile,
  });

  final String guardId;
  final VoidCallback? onUpdate;
  final VoidCallback? onCancel;
  final VoidCallback? onChangePhoto;
  final VoidCallback? onDeactivate;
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

  void _handleCancel(BuildContext context) {
    if (onCancel != null) {
      onCancel!();
      return;
    }
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.guards);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = AppResponsive.pagePaddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Theme(
        data: theme.copyWith(
          appBarTheme: theme.appBarTheme.copyWith(centerTitle: true),
        ),
        child: AppScaffold(
          title: 'Edit Guard',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _handleCancel(context),
          ),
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
                      child: EditGuardForm(
                        guardId: guardId,
                        onUpdate: onUpdate ?? () {},
                        onCancel: () => _handleCancel(context),
                        onChangePhoto: onChangePhoto ?? () {},
                        onDeactivate: onDeactivate ?? () {},
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
