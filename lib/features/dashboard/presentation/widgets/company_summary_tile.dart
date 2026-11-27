import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:flutter/material.dart';

/// Company row for the Home "Today's Companies" section.
///
/// Visual structure mirrors [TeamMemberTile] to preserve the Figma layout.
class CompanySummaryTile extends StatelessWidget {
  const CompanySummaryTile({
    required this.summary,
    required this.onTap,
    super.key,
  });

  final CompanySummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);
    final radius = BorderRadius.circular(AppRadius.lg);
    final coverage = summary.totalEmployees == 0
        ? 0
        : (((summary.present + summary.absent) / summary.totalEmployees) * 100)
            .round();

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    width: AppDimensions.iconLg + AppSpacing.md,
                    height: AppDimensions.iconLg + AppSpacing.md,
                    child: ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.apartment_outlined,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.companyName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${summary.totalEmployees} guards • '
                        'P ${summary.present} · A ${summary.absent} · '
                        'NM ${summary.notMarked}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: semantic.infoContainer,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    '$coverage%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantic.info,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
