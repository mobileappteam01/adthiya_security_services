import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/dashboard/presentation/widgets/kpi_stat_card.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:flutter/material.dart';

/// Annual KPIs and incident trend chart for a guard profile.
class GuardPerformanceCard extends StatelessWidget {
  const GuardPerformanceCard({
    required this.attendanceRate,
    required this.attendanceDelta,
    required this.workingDays,
    required this.absentDays,
    required this.lateArrivals,
    required this.extraHours,
    required this.incidentLabels,
    required this.incidentValues,
    super.key,
    this.incidentPeriodLabel = 'Last 6 Months',
  });

  final String attendanceRate;
  final String attendanceDelta;
  final String workingDays;
  final String absentDays;
  final String lateArrivals;
  final String extraHours;
  final List<String> incidentLabels;
  final List<double> incidentValues;
  final String incidentPeriodLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);
    final crossAxisCount = AppResponsive.isCompact(context) ? 2 : 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Annual Performance Analytics',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  const spacing = AppSpacing.sm;
                  final tileWidth =
                      (constraints.maxWidth - spacing * (crossAxisCount - 1)) /
                          crossAxisCount;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: tileWidth,
                        height: AppDimensions.buttonHeight * 2.2,
                        child: _MetricTile(
                          icon: Icons.calendar_month_outlined,
                          value: attendanceRate,
                          label: 'ATTENDANCE RATE',
                          backgroundColor: semantic.successContainer,
                          accentColor: semantic.success,
                          badge: KpiBadge(
                            label: attendanceDelta,
                            backgroundColor: semantic.success.withOpacity(0.15),
                            foregroundColor: semantic.success,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        height: AppDimensions.buttonHeight * 2.2,
                        child: _MetricTile(
                          icon: Icons.work_outline,
                          value: workingDays,
                          label: 'WORKING DAYS',
                          backgroundColor: semantic.infoContainer,
                          accentColor: semantic.info,
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        height: AppDimensions.buttonHeight * 2.2,
                        child: _MetricTile(
                          icon: Icons.gpp_bad_outlined,
                          value: absentDays,
                          label: 'ABSENT DAYS',
                          backgroundColor: theme.colorScheme.errorContainer,
                          accentColor: theme.colorScheme.error,
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        height: AppDimensions.buttonHeight * 2.2,
                        child: _MetricTile(
                          icon: Icons.alarm_outlined,
                          value: lateArrivals,
                          label: 'LATE ARRIVALS',
                          backgroundColor: semantic.warningContainer,
                          accentColor: semantic.warning,
                        ),
                      ),
                      SizedBox(
                        width: tileWidth,
                        height: AppDimensions.buttonHeight * 2.2,
                        child: _MetricTile(
                          icon: Icons.more_time_outlined,
                          value: extraHours,
                          label: 'EXTRA HOURS',
                          backgroundColor: semantic.infoContainer,
                          accentColor: semantic.info,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Incident Reports Trend',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    incidentPeriodLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: AspectRatio(
                  aspectRatio: 2.1,
                  child: CustomPaint(
                    painter: _IncidentBarPainter(
                      values: incidentValues,
                      labels: incidentLabels,
                      barColor: theme.colorScheme.primary,
                      highlightColor: theme.colorScheme.inverseSurface,
                      labelColor: theme.colorScheme.onSurfaceVariant,
                      textStyle: theme.textTheme.labelSmall!,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.backgroundColor,
    required this.accentColor,
    this.badge,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color backgroundColor;
  final Color accentColor;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: AppDimensions.iconMd),
              const Spacer(),
              if (badge != null) badge!,
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _IncidentBarPainter extends CustomPainter {
  _IncidentBarPainter({
    required this.values,
    required this.labels,
    required this.barColor,
    required this.highlightColor,
    required this.labelColor,
    required this.textStyle,
  });

  final List<double> values;
  final List<String> labels;
  final Color barColor;
  final Color highlightColor;
  final Color labelColor;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }

    final maxValue = values.reduce((a, b) => a > b ? a : b);
    const labelHeight = AppSpacing.lg;
    final chartHeight = size.height - labelHeight;
    final slotWidth = size.width / values.length;
    final barWidth = slotWidth * 0.45;

    for (var i = 0; i < values.length; i++) {
      final normalized = maxValue == 0 ? 0.0 : values[i] / maxValue;
      final barHeight = chartHeight * normalized.clamp(0.08, 1.0);
      final left = slotWidth * i + (slotWidth - barWidth) / 2;
      final top = chartHeight - barHeight;
      final isLast = i == values.length - 1;
      final paint = Paint()
        ..color = isLast ? highlightColor : barColor
        ..style = PaintingStyle.fill;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        const Radius.circular(AppRadius.xs),
      );
      canvas.drawRRect(rect, paint);

      if (i < labels.length) {
        final tp = TextPainter(
          text: TextSpan(
            text: labels[i],
            style: textStyle.copyWith(color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: slotWidth);

        tp.paint(
          canvas,
          Offset(
            slotWidth * i + (slotWidth - tp.width) / 2,
            size.height - tp.height,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IncidentBarPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.labels != labels ||
        oldDelegate.barColor != barColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}
