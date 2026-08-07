import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/utils/decimal_hours_duration.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/attendance_shift_selector.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum PersonnelStatus { present, absent, extraHours }

/// Personnel directory list card.
class PersonnelCard extends StatefulWidget {
  const PersonnelCard({
    required this.name,
    required this.guardId,
    required this.location,
    required this.shiftLabel,
    required this.status,
    required this.onCall,
    required this.onEdit,
    required this.onDelete,
    required this.onViewProfile,
    super.key,
    this.avatarUrl,
    this.extraHoursHr,
    this.extraHoursMin,
    this.hasExtraHoursValue = false,
    this.attendanceChoice,
    this.isAttendanceLoading = false,
    this.isOvertimeLoading = false,
    this.isAttendanceLocked = false,
    this.errorMessage,
    this.onAttendanceMarked,
    this.onAttendanceLockedTap,
    this.onExtraHoursSubmitted,
  });

  final String name;
  final String guardId;
  final String location;
  final String shiftLabel;
  final PersonnelStatus status;
  final VoidCallback onCall;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onViewProfile;
  final String? avatarUrl;

  /// Pre-converted hours part (e.g. `1` from `1.5`); empty when null.
  final String? extraHoursHr;

  /// Pre-converted minutes part (e.g. `30` from `1.5`); empty when null.
  final String? extraHoursMin;

  /// Whether a today overtime value exists (even if both parts are `0`).
  final bool hasExtraHoursValue;

  /// Today's attendance selection from the bloc (`null` when unmarked).
  final AttendanceMarkChoice? attendanceChoice;
  final bool isAttendanceLoading;
  final bool isOvertimeLoading;

  /// When true, today's attendance already exists and cannot be changed.
  final bool isAttendanceLocked;
  final String? errorMessage;
  final ValueChanged<AttendanceMarkChoice>? onAttendanceMarked;
  final VoidCallback? onAttendanceLockedTap;
  final ValueChanged<double>? onExtraHoursSubmitted;

  @override
  State<PersonnelCard> createState() => _PersonnelCardState();
}

class _PersonnelCardState extends State<PersonnelCard> {
  late final TextEditingController _hoursController;
  late final TextEditingController _minutesController;
  String? _localValidationError;

  @override
  void initState() {
    super.initState();
    _hoursController = TextEditingController(text: widget.extraHoursHr ?? '');
    _minutesController =
        TextEditingController(text: widget.extraHoursMin ?? '');
  }

  @override
  void didUpdateWidget(covariant PersonnelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final overtimeSettled =
        oldWidget.isOvertimeLoading && !widget.isOvertimeLoading;
    if (overtimeSettled ||
        oldWidget.extraHoursHr != widget.extraHoursHr ||
        oldWidget.extraHoursMin != widget.extraHoursMin) {
      final nextHours = widget.extraHoursHr ?? '';
      final nextMinutes = widget.extraHoursMin ?? '';
      if (_hoursController.text != nextHours) {
        _hoursController.text = nextHours;
      }
      if (_minutesController.text != nextMinutes) {
        _minutesController.text = nextMinutes;
      }
      if (_localValidationError != null) {
        setState(() => _localValidationError = null);
      }
    }
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  void _submitExtraHours() {
    if (widget.isOvertimeLoading || widget.onExtraHoursSubmitted == null) {
      return;
    }

    final total = DecimalHoursDuration.tryFromFieldTexts(
      hoursText: _hoursController.text,
      minutesText: _minutesController.text,
    );
    if (total == null) {
      setState(() {
        _localValidationError = 'Minutes must be between 0 and 59.';
      });
      return;
    }

    if (total <= 0 && !widget.hasExtraHoursValue) {
      return;
    }

    if (_localValidationError != null) {
      setState(() => _localValidationError = null);
    }
    widget.onExtraHoursSubmitted!(total);
  }

  Future<void> _showActionsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Call'),
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onCall();
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onEdit();
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  'Delete',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onDelete();
                },
              ),
            ],
          ),
        );
      },
    );
  }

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
            child: InkWell(
              onLongPress: _showActionsSheet,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                                child: SizedBox(
                                  width: avatarSize,
                                  height: avatarSize,
                                  child: widget.avatarUrl != null
                                      ? Image.network(
                                          widget.avatarUrl!,
                                          fit: BoxFit.cover,
                                        )
                                      : ColoredBox(
                                          color: theme.colorScheme
                                              .surfaceContainerHighest,
                                          child: Icon(
                                            Icons.person,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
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
                                      widget.name,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xxs),
                                    Text(
                                      'ID: ${widget.guardId}',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    _MetaRow(
                                      icon: Icons.location_on_outlined,
                                      text: widget.location,
                                    ),
                                    if (widget.shiftLabel.trim().isNotEmpty &&
                                        widget.shiftLabel.trim() != '—') ...[
                                      const SizedBox(height: AppSpacing.xxs),
                                      _MetaRow(
                                        icon: Icons.schedule_outlined,
                                        text: widget.shiftLabel,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: _showActionsSheet,
                                icon: Icon(
                                  Icons.more_vert_rounded,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AttendanceShiftSelector(
                            selected: widget.attendanceChoice,
                            isLoading: widget.isAttendanceLoading,
                            isLocked: widget.isAttendanceLocked,
                            onLockedTap: () =>
                                widget.onAttendanceLockedTap?.call(),
                            onSelected: (choice) =>
                                widget.onAttendanceMarked?.call(choice),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Divider(
                            height: 1,
                            color: theme.colorScheme.outlineVariant,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: _ExtraHoursFields(
                                  hoursController: _hoursController,
                                  minutesController: _minutesController,
                                  enabled: !widget.isOvertimeLoading,
                                  onChanged: () {
                                    if (_localValidationError != null) {
                                      setState(
                                        () => _localValidationError = null,
                                      );
                                    } else {
                                      setState(() {});
                                    }
                                  },
                                  onSubmitted: _submitExtraHours,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              if (widget.isOvertimeLoading)
                                const SizedBox(
                                  width: AppDimensions.buttonMinWidth,
                                  height: AppDimensions.buttonHeight -
                                      AppSpacing.xs,
                                  child: Center(
                                    child: AppLoader(size: AppLoaderSize.sm),
                                  ),
                                )
                              else
                                SizedBox(
                                  height: AppDimensions.buttonHeight -
                                      AppSpacing.xs,
                                  child: PrimaryButton(
                                    label: 'View Profile',
                                    onPressed: widget.onViewProfile,
                                    isExpanded: false,
                                  ),
                                ),
                            ],
                          ),
                    if (_localValidationError != null ||
                        widget.errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        _localValidationError ?? widget.errorMessage!,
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
      ),
    );
  }

  Color _accentColor(ThemeData theme, AppSemanticColors semantic) {
    return switch (widget.status) {
      PersonnelStatus.present => semantic.success,
      PersonnelStatus.absent => theme.colorScheme.error,
      PersonnelStatus.extraHours => semantic.warning,
    };
  }
}

class _ExtraHoursFields extends StatelessWidget {
  const _ExtraHoursFields({
    required this.hoursController,
    required this.minutesController,
    required this.onChanged,
    required this.onSubmitted,
    required this.enabled,
  });

  final TextEditingController hoursController;
  final TextEditingController minutesController;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);
    final filled = hoursController.text.trim().isNotEmpty ||
        minutesController.text.trim().isNotEmpty;
    final accent = filled ? semantic.info : theme.colorScheme.outline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Extra Hours',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            _TimeBox(
              controller: hoursController,
              accent: accent,
              filled: filled,
              enabled: enabled,
              mode: _TimeBoxMode.hours,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              child: Text(
                'Hr :',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: filled ? semantic.info : theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _TimeBox(
              controller: minutesController,
              accent: accent,
              filled: filled,
              enabled: enabled,
              mode: _TimeBoxMode.minutes,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              'Min',
              style: theme.textTheme.labelMedium?.copyWith(
                color: filled ? semantic.info : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

enum _TimeBoxMode { hours, minutes }

class _TimeBox extends StatelessWidget {
  const _TimeBox({
    required this.controller,
    required this.accent,
    required this.filled,
    required this.enabled,
    required this.mode,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final Color accent;
  final bool filled;
  final bool enabled;
  final _TimeBoxMode mode;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = AppSemanticColors.of(context);
    const size = AppDimensions.iconLg + AppSpacing.xxs;

    return SizedBox(
      width: size,
      height: size,
      child: TextField(
        controller: controller,
        enabled: enabled,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(mode == _TimeBoxMode.hours ? 3 : 2),
          if (mode == _TimeBoxMode.minutes) const _MaxIntInputFormatter(59),
        ],
        style: theme.textTheme.titleSmall?.copyWith(
          color: filled ? semantic.info : theme.colorScheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: theme.colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            borderSide: BorderSide(color: accent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            borderSide: BorderSide(color: accent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            borderSide: BorderSide(color: semantic.info, width: 1.5),
          ),
        ),
        onChanged: (_) => onChanged(),
        onSubmitted: (_) => onSubmitted(),
      ),
    );
  }
}

/// Rejects typed values greater than [max] (inclusive).
class _MaxIntInputFormatter extends TextInputFormatter {
  const _MaxIntInputFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.trim();
    if (text.isEmpty) {
      return newValue;
    }
    final value = int.tryParse(text);
    if (value == null || value > max) {
      return oldValue;
    }
    return newValue;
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
