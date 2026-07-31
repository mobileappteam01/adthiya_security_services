import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:flutter/material.dart';

/// Application-wide scaffold with consistent chrome hooks.
///
/// Ready for future app bars, drawers, and bottom navigation without forcing
/// feature-specific layout decisions.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.endDrawer,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.resizeToAvoidBottomInset = true,
    this.extendBody = false,
    this.backgroundColor,
  });

  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final Widget? endDrawer;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final bool resizeToAvoidBottomInset;
  final bool extendBody;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final hasAppBar = title != null ||
        leading != null ||
        (actions != null && actions!.isNotEmpty);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: hasAppBar
          ? AppBar(
              title: title != null ? Text(title!) : null,
              actions: actions,
              leading: leading,
              automaticallyImplyLeading: automaticallyImplyLeading,
              toolbarHeight: AppDimensions.appBarHeight,
            )
          : null,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      drawer: drawer,
      endDrawer: endDrawer,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      extendBody: extendBody,
    );
  }
}
