import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_attendance_record.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Present / Absent attendance choice with required shift for Present.
enum AttendanceMarkChoice { day, night, both, absent }

extension AttendanceMarkChoiceX on AttendanceMarkChoice {
  GuardAttendanceStatus get status => switch (this) {
        AttendanceMarkChoice.day ||
        AttendanceMarkChoice.night ||
        AttendanceMarkChoice.both =>
          GuardAttendanceStatus.present,
        AttendanceMarkChoice.absent => GuardAttendanceStatus.absent,
      };

  GuardAttendanceShift? get shift => switch (this) {
        AttendanceMarkChoice.day => GuardAttendanceShift.day,
        AttendanceMarkChoice.night => GuardAttendanceShift.night,
        AttendanceMarkChoice.both => GuardAttendanceShift.both,
        AttendanceMarkChoice.absent => null,
      };

  String get label => switch (this) {
        AttendanceMarkChoice.day => 'Day',
        AttendanceMarkChoice.night => 'Night',
        AttendanceMarkChoice.both => 'Both',
        AttendanceMarkChoice.absent => 'Absent',
      };

  IconData get icon => switch (this) {
        AttendanceMarkChoice.day => Icons.wb_sunny_outlined,
        AttendanceMarkChoice.night => Icons.nightlight_round,
        AttendanceMarkChoice.both => Icons.sync_alt_rounded,
        AttendanceMarkChoice.absent => Icons.person_off_outlined,
      };

  static AttendanceMarkChoice? fromAttendance({
    required GuardAttendanceStatus status,
    GuardAttendanceShift? shift,
  }) {
    return switch (status) {
      GuardAttendanceStatus.unmarked => null,
      GuardAttendanceStatus.absent => AttendanceMarkChoice.absent,
      GuardAttendanceStatus.present => switch (shift) {
          GuardAttendanceShift.day => AttendanceMarkChoice.day,
          GuardAttendanceShift.night => AttendanceMarkChoice.night,
          GuardAttendanceShift.both => AttendanceMarkChoice.both,
          null => null,
        },
    };
  }
}

/// Premium segmented attendance control (Day / Night / Both / Absent).
class AttendanceShiftSelector extends StatelessWidget {
  const AttendanceShiftSelector({
    required this.selected,
    required this.onSelected,
    required this.onLockedTap,
    super.key,
    this.isLoading = false,
    this.isLocked = false,
  });

  final AttendanceMarkChoice? selected;
  final ValueChanged<AttendanceMarkChoice> onSelected;
  final VoidCallback onLockedTap;
  final bool isLoading;
  final bool isLocked;

  static const _choices = AttendanceMarkChoice.values;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              "Today's attendance",
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            const Spacer(),
            if (isLoading)
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.primary,
                ),
              )
            else if (isLocked)
              Text(
                'Locked',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.55),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _choices.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: _AttendanceChip(
                    choice: _choices[i],
                    selected: selected == _choices[i],
                    enabled: !isLoading,
                    locked: isLocked,
                    onTap: () {
                      if (isLoading) {
                        return;
                      }
                      if (isLocked) {
                        onLockedTap();
                        return;
                      }
                      HapticFeedback.selectionClick();
                      onSelected(_choices[i]);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AttendanceChip extends StatelessWidget {
  const _AttendanceChip({
    required this.choice,
    required this.selected,
    required this.enabled,
    required this.locked,
    required this.onTap,
  });

  final AttendanceMarkChoice choice;
  final bool selected;
  final bool enabled;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAbsent = choice == AttendanceMarkChoice.absent;

    final Color selectedBackground;
    final Color selectedForeground;
    if (isAbsent) {
      selectedBackground = theme.colorScheme.error;
      selectedForeground = theme.colorScheme.onError;
    } else {
      selectedBackground = theme.colorScheme.primary;
      selectedForeground = theme.colorScheme.onPrimary;
    }

    final background =
        selected ? selectedBackground : theme.colorScheme.surface;
    final foreground = selected
        ? selectedForeground
        : theme.colorScheme.onSurfaceVariant;
    final borderColor = selected
        ? selectedBackground
        : theme.colorScheme.outlineVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xs,
            horizontal: AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: borderColor),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: selectedBackground.withOpacity(0.22),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Opacity(
            opacity: locked && !selected ? 0.55 : 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  choice.icon,
                  size: 16,
                  color: selected
                      ? selectedForeground
                      : (isAbsent
                          ? theme.colorScheme.error
                          : foreground),
                ),
                const SizedBox(height: 2),
                Text(
                  choice.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    letterSpacing: 0.1,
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
