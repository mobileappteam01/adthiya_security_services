import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:adithya_security_services/shared/widgets/secondary_button.dart';
import 'package:flutter/material.dart';

/// Generic error-state placeholder with optional retry actions.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    super.key,
    this.title,
    this.icon,
    this.retryLabel = 'Retry',
    this.onRetry,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String message;
  final String? title;
  final IconData? icon;
  final String retryLabel;
  final VoidCallback? onRetry;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.maxContentWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon ?? Icons.error_outline,
                size: AppDimensions.emptyIllustrationSize / 2,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title ?? 'Something went wrong',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: retryLabel,
                  onPressed: onRetry,
                  isExpanded: false,
                ),
              ],
              if (secondaryLabel != null && onSecondary != null) ...[
                const SizedBox(height: AppSpacing.xs),
                SecondaryButton(
                  label: secondaryLabel!,
                  onPressed: onSecondary,
                  isExpanded: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
