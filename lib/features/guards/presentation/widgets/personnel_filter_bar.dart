import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum PersonnelFilter { all, present, absent, extraHours }

/// Horizontal status filter chips for the personnel directory.
class PersonnelFilterBar extends StatelessWidget {
  const PersonnelFilterBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final PersonnelFilter selected;
  final ValueChanged<PersonnelFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = <(PersonnelFilter, String)>[
      (PersonnelFilter.all, 'ALL'),
      (PersonnelFilter.present, 'PRESENT'),
      (PersonnelFilter.absent, 'ABSENT'),
      (PersonnelFilter.extraHours, 'EXTRA HOURS'),
    ];

    return SizedBox(
      height: AppSpacing.xl + AppSpacing.sm,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final item = items[index];
          return _FilterChip(
            label: item.$2,
            selected: item.$1 == selected,
            onTap: () => onSelected(item.$1),
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadius.full);

    return Material(
      color: selected ? theme.colorScheme.primary : theme.colorScheme.surface,
      elevation: selected ? 0 : 1,
      shadowColor: theme.colorScheme.shadow.withOpacity(0.18),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: selected
            ? BorderSide.none
            : BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Center(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
