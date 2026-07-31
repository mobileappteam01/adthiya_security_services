import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/add_guard_form.dart';
import 'package:adithya_security_services/shared/widgets/agent_bottom_nav.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Add New Guard screen — UI only (no Bloc / API).
class AddGuardPage extends StatelessWidget {
  const AddGuardPage({
    super.key,
    this.onSave,
    this.onCancel,
    this.onUploadPhoto,
    this.onFabPressed,
    this.onNavReports,
    this.onNavProfile,
  });

  final VoidCallback? onSave;
  final VoidCallback? onCancel;
  final VoidCallback? onUploadPhoto;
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
        title: 'Add New Guard',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _handleCancel(context),
        ),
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
                    child: AddGuardForm(
                      onSave: onSave ?? () {},
                      onCancel: () => _handleCancel(context),
                      onUploadPhoto: onUploadPhoto ?? () {},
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
