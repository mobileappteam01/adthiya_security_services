import 'dart:async';

import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/domain/usecases/check_auth_session_use_case.dart';
import 'package:adithya_security_services/shared/widgets/app_logo.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Brand splash screen — restores session from SecureStorage when finished.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.onFinished,
    this.displayDuration = const Duration(milliseconds: 1800),
  });

  /// Optional override (tests). Defaults to token-based navigation.
  final VoidCallback? onFinished;

  final Duration displayDuration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.displayDuration, _finish);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!mounted) {
      return;
    }
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }

    final result = await getIt<CheckAuthSessionUseCase>().execute();
    if (!mounted) {
      return;
    }

    final hasSession = switch (result) {
      Success(:final data) => data,
      FailureResult() => false,
    };

    context.go(hasSession ? AppRoutes.dashboard : AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final logoWidth = (size.shortestSide * 0.42).clamp(140.0, 220.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: AppScaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppResponsive.pagePaddingOf(context),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppLogo(width: logoWidth),
                  SizedBox(height: size.height * 0.04),
                  Text(
                    'ADITHYA',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'SECURITY SERVICES',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.iconMd),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
