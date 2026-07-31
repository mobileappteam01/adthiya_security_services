import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Top KPI strip for the reports screen.
class ReportsKpiSection extends StatelessWidget {
  const ReportsKpiSection({
    super.key,
    this.totalGuards = '42',
    this.guardsTrend = '+2 from last month',
    this.avgShift = '8.5h',
    this.avgShiftThreshold = 'Normal threshold: 8.0h',
    this.attendancePercent = 0.92,
  });

  final String totalGuards;
  final String guardsTrend;
  final String avgShift;
  final String avgShiftThreshold;
  final double attendancePercent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);

    return Column(
      children: [
        _TotalGuardsCard(
          value: totalGuards,
          trend: guardsTrend,
          backgroundColor: semantic.successContainer,
          borderColor: semantic.success.withOpacity(0.35),
          accentColor: semantic.success,
          onAccentColor: semantic.onSuccessContainer,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _AvgShiftCard(
                value: avgShift,
                threshold: avgShiftThreshold,
                backgroundColor: semantic.infoContainer,
                borderColor: semantic.info.withOpacity(0.35),
                accentColor: semantic.info,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _AttendanceCard(
                percent: attendancePercent,
                backgroundColor: theme.colorScheme.secondaryContainer,
                borderColor: theme.colorScheme.primary.withOpacity(0.45),
                accentColor: theme.colorScheme.primary,
                trackColor: theme.colorScheme.inverseSurface,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TotalGuardsCard extends StatelessWidget {
  const _TotalGuardsCard({
    required this.value,
    required this.trend,
    required this.backgroundColor,
    required this.borderColor,
    required this.accentColor,
    required this.onAccentColor,
  });

  final String value;
  final String trend;
  final Color backgroundColor;
  final Color borderColor;
  final Color accentColor;
  final Color onAccentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL GUARDS',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  value,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: AppDimensions.iconSm,
                      color: accentColor,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        trend,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: onAccentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.security,
            size: AppDimensions.iconLg * 2.2,
            color: accentColor.withOpacity(0.28),
          ),
        ],
      ),
    );
  }
}

class _AvgShiftCard extends StatelessWidget {
  const _AvgShiftCard({
    required this.value,
    required this.threshold,
    required this.backgroundColor,
    required this.borderColor,
    required this.accentColor,
  });

  final String value;
  final String threshold;
  final Color backgroundColor;
  final Color borderColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'AVG. SHIFT',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Icon(
                Icons.schedule,
                size: AppDimensions.iconSm,
                color: accentColor,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            threshold,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({
    required this.percent,
    required this.backgroundColor,
    required this.borderColor,
    required this.accentColor,
    required this.trackColor,
  });

  final double percent;
  final Color backgroundColor;
  final Color borderColor;
  final Color accentColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = percent.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ATTENDANCE %',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Icon(
                Icons.verified_user_outlined,
                size: AppDimensions.iconSm,
                color: accentColor,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${(clamped * 100).round()}%',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: SizedBox(
              height: AppSpacing.xs,
              child: Row(
                children: [
                  Expanded(
                    flex: (clamped * 100).round().clamp(1, 100),
                    child: ColoredBox(color: accentColor),
                  ),
                  Expanded(
                    flex: ((1 - clamped) * 100).round().clamp(1, 100),
                    child: ColoredBox(color: trackColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
