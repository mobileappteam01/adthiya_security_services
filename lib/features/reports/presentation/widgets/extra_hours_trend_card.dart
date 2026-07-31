import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Extra hours area chart for reports.
class ExtraHoursTrendCard extends StatelessWidget {
  const ExtraHoursTrendCard({
    required this.values,
    required this.startLabel,
    required this.endLabel,
    super.key,
    this.periodLabel = 'Last 7 Days',
    this.onPeriodTap,
  });

  final List<double> values;
  final String startLabel;
  final String endLabel;
  final String periodLabel;
  final VoidCallback? onPeriodTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withOpacity(0.55),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Extra Hours Trend',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Material(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: InkWell(
                  onTap: onPeriodTap,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: AppSpacing.xs,
                          height: AppSpacing.xs,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onPrimary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          periodLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AspectRatio(
            aspectRatio: 2.1,
            child: CustomPaint(
              painter: _ExtraHoursChartPainter(
                values: values,
                lineColor: theme.colorScheme.primary,
                fillColor: theme.colorScheme.primary,
                pointColor: theme.colorScheme.inverseSurface,
                gridColor: theme.colorScheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Text(
                startLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                endLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExtraHoursChartPainter extends CustomPainter {
  _ExtraHoursChartPainter({
    required this.values,
    required this.lineColor,
    required this.fillColor,
    required this.pointColor,
    required this.gridColor,
  });

  final List<double> values;
  final Color lineColor;
  final Color fillColor;
  final Color pointColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      return;
    }

    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final range = (maxValue - minValue).clamp(1, double.infinity);
    final dx = size.width / (values.length - 1).clamp(1, values.length);

    Offset pointFor(int index) {
      final normalized = (values[index] - minValue) / range;
      final x = dx * index;
      final y =
          size.height - (normalized * size.height * 0.78) - size.height * 0.1;
      return Offset(x, y);
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < values.length; i++) {
      final x = dx * i;
      const dash = 4.0;
      var y = 0.0;
      while (y < size.height) {
        canvas.drawLine(Offset(x, y), Offset(x, y + dash), gridPaint);
        y += dash * 2;
      }
    }

    final path = Path()..moveTo(pointFor(0).dx, pointFor(0).dy);
    for (var i = 1; i < values.length; i++) {
      final previous = pointFor(i - 1);
      final current = pointFor(i);
      final controlX = (previous.dx + current.dx) / 2;
      path.cubicTo(
        controlX,
        previous.dy,
        controlX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fillColor.withOpacity(0.4),
          fillColor.withOpacity(0.02),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final pointPaint = Paint()..color = pointColor;
    for (var i = 0; i < values.length; i++) {
      canvas.drawCircle(pointFor(i), 3.5, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ExtraHoursChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor;
  }
}
