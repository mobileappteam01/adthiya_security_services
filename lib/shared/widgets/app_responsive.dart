import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// Responsive breakpoints and helpers for mobile / tablet / foldables.
enum AppWindowSize {
  compact,
  medium,
  expanded,
}

/// Layout utilities derived from [MediaQuery] / [LayoutBuilder].
abstract final class AppResponsive {
  static AppWindowSize windowSizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < AppDimensions.mobileBreakpoint) {
      return AppWindowSize.compact;
    }
    if (width < AppDimensions.tabletBreakpoint) {
      return AppWindowSize.medium;
    }
    return AppWindowSize.expanded;
  }

  static bool isCompact(BuildContext context) =>
      windowSizeOf(context) == AppWindowSize.compact;

  static bool isMedium(BuildContext context) =>
      windowSizeOf(context) == AppWindowSize.medium;

  static bool isExpanded(BuildContext context) =>
      windowSizeOf(context) == AppWindowSize.expanded;

  static bool isLandscape(BuildContext context) =>
      MediaQuery.orientationOf(context) == Orientation.landscape;

  /// Horizontal page inset that scales with window size.
  static double pagePaddingOf(BuildContext context) {
    return switch (windowSizeOf(context)) {
      AppWindowSize.compact => AppSpacing.md,
      AppWindowSize.medium => AppSpacing.lg,
      AppWindowSize.expanded => AppSpacing.xl,
    };
  }

  /// Max content width for readable forms on large screens.
  static double contentMaxWidthOf(BuildContext context) {
    return switch (windowSizeOf(context)) {
      AppWindowSize.compact => double.infinity,
      AppWindowSize.medium => AppDimensions.maxContentWidth,
      AppWindowSize.expanded => AppDimensions.maxContentWidth,
    };
  }
}

/// Centers children and constrains width on tablet / desktop.
class AppResponsiveConstraint extends StatelessWidget {
  const AppResponsiveConstraint({
    required this.child,
    super.key,
    this.maxWidth,
    this.padding,
  });

  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final resolvedPadding = padding ??
        EdgeInsets.symmetric(
          horizontal: AppResponsive.pagePaddingOf(context),
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = maxWidth ?? AppResponsive.contentMaxWidthOf(context);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width.isFinite ? width : constraints.maxWidth,
            ),
            child: Padding(
              padding: resolvedPadding,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
