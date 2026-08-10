import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:adithya_security_services/shared/widgets/app_text_field.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';

/// Login form surface matching the Agent Login card.
class LoginFormCard extends StatefulWidget {
  const LoginFormCard({
    required this.onLogin,
    required this.onForgotPassword,
    super.key,
    this.isLoading = false,
    this.mobileErrorText,
    this.passwordErrorText,
  });

  final void Function(String mobile, String password) onLogin;
  final VoidCallback onForgotPassword;
  final bool isLoading;
  final String? mobileErrorText;
  final String? passwordErrorText;

  @override
  State<LoginFormCard> createState() => _LoginFormCardState();
}

class _LoginFormCardState extends State<LoginFormCard> {
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  String? _localMobileError;
  String? _localPasswordError;

  @override
  void dispose() {
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final mobile = _mobileController.text.trim();
    final password = _passwordController.text;
    var hasError = false;

    setState(() {
      _localMobileError = mobile.isEmpty ? 'Mobile number is required' : null;
      _localPasswordError = password.isEmpty ? 'Password is required' : null;
      hasError = _localMobileError != null || _localPasswordError != null;
    });

    if (hasError || widget.isLoading) {
      return;
    }

    widget.onLogin(mobile, password);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final mobileError = _localMobileError ?? widget.mobileErrorText;
    final passwordError = _localPasswordError ?? widget.passwordErrorText;

    return AppCard(
      elevation: 2,
      showBorder: false,
      borderRadius: AppRadius.lgAll,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel(text: 'Mobile'),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            controller: _mobileController,
            hint: 'Enter Your Mail / Mobile Number',
            errorText: mobileError,
            enabled: !widget.isLoading,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            prefix: Icon(Icons.phone_android_outlined, color: primary),
            onChanged: (_) {
              if (_localMobileError != null) {
                setState(() => _localMobileError = null);
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          const _FieldLabel(text: 'Password'),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            controller: _passwordController,
            hint: 'Enter Your Password',
            errorText: passwordError,
            enabled: !widget.isLoading,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            prefix: Icon(Icons.lock_outline, color: primary),
            suffix: IconButton(
              onPressed: widget.isLoading
                  ? null
                  : () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: theme.colorScheme.onSurface,
              ),
            ),
            onChanged: (_) {
              if (_localPasswordError != null) {
                setState(() => _localPasswordError = null);
              }
            },
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              SizedBox(
                width: AppDimensions.iconMd,
                height: AppDimensions.iconMd,
                child: Checkbox(
                  value: _rememberMe,
                  onChanged: widget.isLoading
                      ? null
                      : (value) {
                          setState(() => _rememberMe = value ?? false);
                        },
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(color: theme.colorScheme.outline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Remember Me',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              // TextButton(
              //   onPressed: widget.isLoading ? null : widget.onForgotPassword,
              //   style: TextButton.styleFrom(
              //     foregroundColor: theme.colorScheme.onSurface,
              //     padding: const EdgeInsets.symmetric(
              //       horizontal: AppSpacing.xs,
              //     ),
              //     minimumSize: Size.zero,
              //     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              //   ),
              //   child: Text(
              //     'Forgot Password?',
              //     style: theme.textTheme.labelLarge?.copyWith(
              //       color: theme.colorScheme.onSurface,
              //       fontWeight: FontWeight.w700,
              //     ),
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Login',
            isLoading: widget.isLoading,
            onPressed: widget.isLoading ? null : _submit,
            trailing: Icon(
              Icons.arrow_forward,
              size: AppDimensions.iconMd,
              color: theme.colorScheme.onPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _SecureAuthDivider(),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _SecureAuthDivider extends StatelessWidget {
  const _SecureAuthDivider();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lineColor = theme.colorScheme.outlineVariant;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.1,
    );

    return Row(
      children: [
        Expanded(child: Divider(color: lineColor, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text('SECURE AUTHENTICATION', style: labelStyle),
        ),
        Expanded(child: Divider(color: lineColor, thickness: 1)),
      ],
    );
  }
}
