import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/theme/app_theme.dart';
import 'package:adithya_security_services/app/theme/app_theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Root application widget.
///
/// Theme, routing, and flavor configuration are composed here. No feature UI
/// belongs in this file.
class App extends StatelessWidget {
  const App({
    required this.routerConfig,
    super.key,
  });

  /// Application [GoRouter] supplied by the composition root.
  final GoRouter routerConfig;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: AppEnvironment.config.appName,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          routerConfig: routerConfig,
        );
      },
    );
  }
}
