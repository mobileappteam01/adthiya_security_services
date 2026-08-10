import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';

enum TeamMemberStatus { present, absent }

/// Guard row for "Today's Team".
class TeamMemberTile extends StatelessWidget {
  const TeamMemberTile({
    required this.name,
    required this.subtitle,
    required this.status,
    required this.onCall,
    required this.onView,
    super.key,
    this.avatarUrl,
    this.viewEnabled = true,
  });

  final String name;
  final String subtitle;
  final TeamMemberStatus status;
  final VoidCallback onCall;
  final VoidCallback onView;
  final String? avatarUrl;
  final bool viewEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);
    final isPresent = status == TeamMemberStatus.present;
    final radius = BorderRadius.circular(AppRadius.lg);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: viewEnabled ? onView : onCall,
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
                    child: avatarUrl != null
                        ? AppNetworkImage(url: avatarUrl!, fit: BoxFit.cover)
                        : ColoredBox(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: Icon(
                              Icons.person,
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
                        name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        subtitle,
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
                    color: isPresent
                        ? semantic.successContainer
                        : theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    isPresent ? 'PRESENT' : 'ABSENT',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isPresent
                          ? semantic.onSuccessContainer
                          : theme.colorScheme.onErrorContainer,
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
