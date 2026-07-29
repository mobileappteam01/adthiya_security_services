import 'package:flutter/material.dart';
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
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Adithya Security Services',
      routerConfig: routerConfig,
    );
  }
}
