import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_semantic_colors.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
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
  final String? extraHoursHr;
  final String? extraHoursMin;

  @override
  State<PersonnelCard> createState() => _PersonnelCardState();
}

class _PersonnelCardState extends State<PersonnelCard> {
  late bool _onDuty;
  late final TextEditingController _hoursController;
  late final TextEditingController _minutesController;

  @override
  void initState() {
    super.initState();
    _onDuty = widget.status != PersonnelStatus.absent;
    _hoursController = TextEditingController(text: widget.extraHoursHr ?? '');
    _minutesController =
        TextEditingController(text: widget.extraHoursMin ?? '');
  }

  @override
  void didUpdateWidget(covariant PersonnelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _onDuty = widget.status != PersonnelStatus.absent;
    }
    if (oldWidget.extraHoursHr != widget.extraHoursHr) {
      _hoursController.text = widget.extraHoursHr ?? '';
    }
    if (oldWidget.extraHoursMin != widget.extraHoursMin) {
      _minutesController.text = widget.extraHoursMin ?? '';
    }
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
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
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: AppSpacing.xxs + 1, color: accent),
              Expanded(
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
                                    const SizedBox(height: AppSpacing.xxs),
                                    _MetaRow(
                                      icon: Icons.schedule_outlined,
                                      text: widget.shiftLabel,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Switch.adaptive(
                                value: _onDuty,
                                onChanged: (value) {
                                  setState(() => _onDuty = value);
                                },
                                activeColor: theme.colorScheme.onPrimary,
                                activeTrackColor: theme.colorScheme.primary,
                              ),
                            ],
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
                                  onChanged: () => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              SizedBox(
                                height:
                                    AppDimensions.buttonHeight - AppSpacing.xs,
                                child: PrimaryButton(
                                  label: 'View Profile',
                                  onPressed: widget.onViewProfile,
                                  isExpanded: false,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
  });

  final TextEditingController hoursController;
  final TextEditingController minutesController;
  final VoidCallback onChanged;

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
              onChanged: onChanged,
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
              onChanged: onChanged,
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

class _TimeBox extends StatelessWidget {
  const _TimeBox({
    required this.controller,
    required this.accent,
    required this.filled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final Color accent;
  final bool filled;
  final VoidCallback onChanged;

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
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(2),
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
      ),
    );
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
