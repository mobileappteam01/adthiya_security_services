import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:flutter/material.dart';

/// Secondary / outlined action button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.isExpanded = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isExpanded;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onPressed != null && !isLoading;

    final child = isLoading
        ? AppLoader(
            size: AppLoaderSize.sm,
            strokeWidth: 2,
            color: theme.colorScheme.primary,
          )
        : _ButtonLabel(label: label, icon: icon);

    final button = OutlinedButton(
      onPressed: enabled ? onPressed : null,
      child: child,
    );

    if (!isExpanded) {
      return button;
    }

    return SizedBox(
      width: double.infinity,
      height: AppDimensions.buttonHeight,
      child: button,
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({
    required this.label,
    this.icon,
  });

  final String label;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    if (icon == null) {
      return Text(label);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        icon!,
        const SizedBox(width: AppSpacing.xs),
        Text(label),
      ],
    );
  }
}
