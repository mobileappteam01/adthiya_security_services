import 'package:adithya_security_services/app/config/app_environment.dart';
import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

/// Contact details card for a guard profile.
class GuardContactInfoCard extends StatelessWidget {
  const GuardContactInfoCard({
    required this.phone,
    required this.email,
    required this.address,
    required this.onEdit,
    super.key,
  });

  final String phone;
  final String email;
  final String address;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enableEdit = AppEnvironment.enableGuardProfileEdit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Contact Info',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            if (enableEdit)
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.tertiary,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Edit',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.tertiary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            children: [
              _ContactRow(
                icon: Icons.phone_iphone_outlined,
                label: 'PHONE',
                value: phone,
              ),
              const SizedBox(height: AppSpacing.md),
              _ContactRow(
                icon: Icons.mail_outline,
                label: 'EMAIL',
                value: email,
              ),
              const SizedBox(height: AppSpacing.md),
              _ContactRow(
                icon: Icons.location_on_outlined,
                label: 'ADDRESS',
                value: address,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: theme.colorScheme.primary,
          size: AppDimensions.iconMd,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
