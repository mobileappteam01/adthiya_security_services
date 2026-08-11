import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_network_image.dart';
import 'package:flutter/material.dart';

/// Gradient hero for the guard profile screen.
class GuardProfileHeader extends StatelessWidget {
  const GuardProfileHeader({
    required this.name,
    required this.guardId,
    required this.role,
    required this.onCall,
    required this.onMessage,
    super.key,
    this.avatarUrl,
    this.isVerified = true,
  });

  final String name;
  final String guardId;
  final String role;
  final VoidCallback onCall;
  final VoidCallback onMessage;
  final String? avatarUrl;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const avatarSize = AppDimensions.iconLg * 3;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.inverseSurface,
          ],
        ),
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.surface,
                    width: 3,
                  ),
                ),
                child: ClipOval(
                  child: avatarUrl != null
                      ? AppNetworkImage(url: avatarUrl!, fit: BoxFit.cover)
                      : ColoredBox(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.person,
                            size: AppDimensions.iconLg,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                ),
              ),
              if (isVerified)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: AppDimensions.iconMd + AppSpacing.xxs,
                    height: AppDimensions.iconMd + AppSpacing.xxs,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.surface,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.check,
                      size: AppDimensions.iconSm,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            name,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onInverseSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _HeaderChip(
                label: 'ID: $guardId',
                backgroundColor:
                    theme.colorScheme.surface.withOpacity(0.18),
                foregroundColor: theme.colorScheme.onInverseSurface,
              ),
              _HeaderChip(
                label: role,
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (AppEnvironment.enableGuardProfileCall ||
              AppEnvironment.enableGuardProfileMessage)
            Row(
              children: [
                if (AppEnvironment.enableGuardProfileCall)
                  Expanded(
                    child: _HeaderActionButton(
                      label: 'Call',
                      icon: Icons.phone_outlined,
                      onPressed: onCall,
                      filled: true,
                    ),
                  ),
                if (AppEnvironment.enableGuardProfileCall &&
                    AppEnvironment.enableGuardProfileMessage)
                  const SizedBox(width: AppSpacing.sm),
                if (AppEnvironment.enableGuardProfileMessage)
                  Expanded(
                    child: _HeaderActionButton(
                      label: 'Message',
                      icon: Icons.chat_bubble_outline,
                      onPressed: onMessage,
                      filled: false,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.filled,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = filled
        ? theme.colorScheme.surface
        : theme.colorScheme.inverseSurface;
    final fg = filled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onInverseSurface;
    final border = filled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.surface.withOpacity(0.55);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: AppDimensions.buttonHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppDimensions.iconMd, color: fg),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
