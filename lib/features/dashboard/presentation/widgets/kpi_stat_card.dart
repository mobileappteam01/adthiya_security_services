import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Compact KPI tile used in the dashboard summary grid.
class KpiStatCard extends StatelessWidget {
  const KpiStatCard({
    required this.title,
    required this.value,
    required this.backgroundColor,
    required this.valueColor,
    super.key,
    this.borderColor,
    this.trailing,
    this.showNotificationDot = false,
    this.onTap,
  });

  final String title;
  final String value;
  final Color backgroundColor;
  final Color valueColor;
  final Color? borderColor;
  final Widget? trailing;
  final bool showNotificationDot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadius.lg);

    return Material(
      color: backgroundColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: borderColor ?? theme.colorScheme.outlineVariant,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (showNotificationDot)
                      Container(
                        width: AppSpacing.xs,
                        height: AppSpacing.xs,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: valueColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small percentage / status chip for KPI cards.
class KpiBadge extends StatelessWidget {
  const KpiBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    super.key,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

/// Faint decorative icon for KPI cards.
class KpiIconMark extends StatelessWidget {
  const KpiIconMark({
    required this.icon,
    required this.color,
    super.key,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: AppDimensions.iconLg + AppSpacing.xs,
      color: color.withOpacity(0.28),
    );
  }
}
