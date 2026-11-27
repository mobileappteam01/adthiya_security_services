import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/attendance_shift_selector.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:adithya_security_services/shared/widgets/app_network_image.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';

enum PersonnelStatus { present, absent }

/// Personnel directory list card.
class PersonnelCard extends StatelessWidget {
  const PersonnelCard({
    required this.name,
    required this.guardId,
    required this.location,
    required this.shiftLabel,
    required this.status,
    required this.onViewProfile,
    super.key,
    this.avatarUrl,
    this.attendanceChoice,
    this.isAttendanceLoading = false,
    this.isAttendanceLocked = false,
    this.errorMessage,
    this.onAttendanceMarked,
    this.onAttendanceLockedTap,
  });

  final String name;
  final String guardId;
  final String location;
  final String shiftLabel;
  final PersonnelStatus status;
  final VoidCallback onViewProfile;
  final String? avatarUrl;

  /// Today's attendance selection from the bloc (`null` when unmarked).
  final AttendanceMarkChoice? attendanceChoice;
  final bool isAttendanceLoading;

  /// When true, today's attendance already exists and cannot be changed.
  final bool isAttendanceLocked;
  final String? errorMessage;
  final ValueChanged<AttendanceMarkChoice>? onAttendanceMarked;
  final VoidCallback? onAttendanceLockedTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);
    final accent = _accentColor(theme, semantic);
    const avatarSize = AppDimensions.iconLg + AppSpacing.lg + AppSpacing.xs;

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.lgAll,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: accent, width: 3),
            ),
          ),
          child: Material(
            color: theme.colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: SizedBox(
                          width: avatarSize,
                          height: avatarSize,
                          child: avatarUrl != null
                              ? AppNetworkImage(
                                  url: avatarUrl!,
                                )
                              : ColoredBox(
                                  color:
                                      theme.colorScheme.surfaceContainerHighest,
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
                              'ID: $guardId',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            _MetaRow(
                              icon: Icons.location_on_outlined,
                              text: location,
                            ),
                            if (shiftLabel.trim().isNotEmpty &&
                                shiftLabel.trim() != '—') ...[
                              const SizedBox(height: AppSpacing.xxs),
                              _MetaRow(
                                icon: Icons.schedule_outlined,
                                text: shiftLabel,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AttendanceShiftSelector(
                    selected: attendanceChoice,
                    isLoading: isAttendanceLoading,
                    isLocked: isAttendanceLocked,
                    onLockedTap: () => onAttendanceLockedTap?.call(),
                    onSelected: (choice) => onAttendanceMarked?.call(choice),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.outlineVariant,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      height: AppDimensions.buttonHeight - AppSpacing.xs,
                      child: PrimaryButton(
                        label: 'View Profile',
                        onPressed: onViewProfile,
                        isExpanded: false,
                      ),
                    ),
                  ),
                  if (errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      errorMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _accentColor(ThemeData theme, AppSemanticColors semantic) {
    return switch (status) {
      PersonnelStatus.present => semantic.success,
      PersonnelStatus.absent => theme.colorScheme.error,
    };
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          icon,
          size: AppDimensions.iconSm,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xxs),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
