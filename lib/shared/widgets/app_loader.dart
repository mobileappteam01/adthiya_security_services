import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Reusable loading indicator sized from design tokens.
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.size = AppLoaderSize.md,
    this.strokeWidth = 3,
    this.color,
    this.message,
  });

  final AppLoaderSize size;
  final double strokeWidth;
  final Color? color;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final indicator = SizedBox(
      width: size.dimension,
      height: size.dimension,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        color: color ?? theme.colorScheme.primary,
      ),
    );

    final messageText = message;
    if (messageText == null) {
      return indicator;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        indicator,
        const SizedBox(height: AppSpacing.md),
        Text(
          messageText,
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Loader size tokens mapped to [AppDimensions].
enum AppLoaderSize {
  sm(AppDimensions.loaderSm),
  md(AppDimensions.loaderMd),
  lg(AppDimensions.loaderLg);

  const AppLoaderSize(this.dimension);

  final double dimension;
}
