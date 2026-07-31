import 'package:adithya_security_services/app/assets/app_assets.dart';
import 'package:adithya_security_services/app/router/app_routes.dart';
import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/authentication/presentation/bloc/authentication_bloc.dart';
import 'package:adithya_security_services/features/authentication/presentation/bloc/authentication_event.dart';
import 'package:adithya_security_services/features/authentication/presentation/bloc/authentication_state.dart';
import 'package:adithya_security_services/features/authentication/presentation/widgets/login_form_card.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Agent login screen wired to [AuthenticationBloc].
class LoginPage extends StatelessWidget {
  const LoginPage({
    super.key,
    this.onForgotPassword,
    this.onPrivacyPolicy,
    this.onSupport,
  });

  final VoidCallback? onForgotPassword;
  final VoidCallback? onPrivacyPolicy;
  final VoidCallback? onSupport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final brandSize = (size.shortestSide * 0.18).clamp(64.0, 88.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: BlocListener<AuthenticationBloc, AuthenticationState>(
        listenWhen: (previous, current) =>
            current is AuthenticationSuccess || current is AuthenticationFailure,
        listener: (context, state) {
          if (state is AuthenticationSuccess) {
            context.go(AppRoutes.dashboard);
            return;
          }
          if (state is AuthenticationFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
        },
        child: AppScaffold(
          backgroundColor: theme.colorScheme.surface,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppResponsive.pagePaddingOf(context),
                    vertical: AppSpacing.lg,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - (AppSpacing.lg * 2),
                        maxWidth: AppResponsive.contentMaxWidthOf(context),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              SizedBox(height: constraints.maxHeight * 0.03),
                              _LoginAuthMark(size: brandSize),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                'Welcome Back',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Agent Login',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              BlocBuilder<AuthenticationBloc,
                                  AuthenticationState>(
                                buildWhen: (previous, current) =>
                                    current is AuthenticationLoading ||
                                    current is AuthenticationInitial ||
                                    current is AuthenticationFailure ||
                                    current is AuthenticationSuccess,
                                builder: (context, state) {
                                  final isLoading =
                                      state is AuthenticationLoading;
                                  return LoginFormCard(
                                    isLoading: isLoading,
                                    onForgotPassword:
                                        onForgotPassword ?? () {},
                                    onLogin: (mobile, password) {
                                      context.read<AuthenticationBloc>().add(
                                            AuthenticationLoginSubmitted(
                                              mobile: mobile,
                                              password: password,
                                            ),
                                          );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                          _LoginFooter(
                            onPrivacyPolicy: onPrivacyPolicy ?? () {},
                            onSupport: onSupport ?? () {},
                          ),
                        ],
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

/// Themed rounded tile hosting the auth brand mark.
class _LoginAuthMark extends StatelessWidget {
  const _LoginAuthMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tileColor = isDark
        ? theme.colorScheme.surfaceContainerHighest
        : theme.colorScheme.inverseSurface;
    final iconPad = size * 0.22;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(iconPad),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(isDark ? 0.35 : 0.18),
            blurRadius: AppSpacing.md,
            offset: const Offset(0, AppSpacing.xxs),
          ),
        ],
      ),
      child: Image.asset(
        AppAssets.authMark,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: 'Adithya auth brand mark',
      ),
    );
  }
}

class _LoginFooter extends StatelessWidget {
  const _LoginFooter({
    required this.onPrivacyPolicy,
    required this.onSupport,
  });

  final VoidCallback onPrivacyPolicy;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkStyle = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    final mutedStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              TextButton(
                onPressed: onPrivacyPolicy,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSurface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text('Privacy Policy', style: linkStyle),
              ),
              TextButton(
                onPressed: onSupport,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSurface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text('Support', style: linkStyle),
              ),
              Text('Version 2.4.0', style: linkStyle),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '© 2026 Adithya Security Services. All rights reserved.',
            textAlign: TextAlign.center,
            style: mutedStyle,
          ),
          const SizedBox(height: AppDimensions.iconSm),
        ],
      ),
    );
  }
}
