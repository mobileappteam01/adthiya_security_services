import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';

/// Top agent greeting header for the home dashboard.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    required this.greeting,
    required this.roleLabel,
    required this.agentId,
    required this.onNotifications,
    super.key,
    this.avatarUrl,
    this.onAvatarTap,
  });

  final String greeting;
  final String roleLabel;
  final String agentId;
  final VoidCallback onNotifications;
  final String? avatarUrl;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          InkWell(
            onTap: onAvatarTap,
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: CircleAvatar(
              radius: AppDimensions.iconLg / 1.4,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              child: avatarUrl == null
                  ? Icon(
                      Icons.person,
                      color: theme.colorScheme.onSurfaceVariant,
                    )
                  : ClipOval(
                      child: SizedBox.expand(
                        child: AppNetworkImage(
                          url: avatarUrl!,
                          fit: BoxFit.cover,
                        ),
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
                  greeting,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  roleLabel,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              agentId,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (AppEnvironment.enableNotifications)
            IconButton(
              onPressed: onNotifications,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.notifications_none_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
