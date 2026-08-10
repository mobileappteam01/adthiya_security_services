import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:adithya_security_services/shared/widgets/app_network_image.dart';
import 'package:adithya_security_services/shared/widgets/app_text_field.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';

/// Edit-guard form body — local UI state only (no Bloc / API).
class EditGuardForm extends StatefulWidget {
  const EditGuardForm({
    required this.guardId,
    required this.onUpdate,
    required this.onCancel,
    required this.onChangePhoto,
    required this.onDeactivate,
    super.key,
    this.initialName = 'Michael Smith',
    this.initialRole = 'Guard',
    this.initialPhone = '+1 (555) 012-3456',
    this.initialEmail = 'michaelsmith@secureguard.com',
    this.initialAddress =
        '821 Skyline View, Apt 4B, Emerald City, EC 90210',
    this.initialSite = 'West Gate',
    this.initialShift = 'Night Guard (22:00 - 06:00)',
    this.initialAttendanceActive = true,
    this.avatarUrl,
  });

  final String guardId;
  final String initialName;
  final String initialRole;
  final String initialPhone;
  final String initialEmail;
  final String initialAddress;
  final String initialSite;
  final String initialShift;
  final bool initialAttendanceActive;
  final String? avatarUrl;
  final VoidCallback onUpdate;
  final VoidCallback onCancel;
  final VoidCallback onChangePhoto;
  final VoidCallback onDeactivate;

  @override
  State<EditGuardForm> createState() => _EditGuardFormState();
}

class _EditGuardFormState extends State<EditGuardForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _guardIdController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;

  late bool _attendanceActive;
  late String _site;
  late String _shift;

  static const _sites = [
    'West Gate',
    'Lobby A',
    'East Wing',
    'Parking Level B',
  ];
  static const _shifts = [
    'Day Guard (08:00 - 18:00)',
    'Night Guard (22:00 - 06:00)',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _guardIdController = TextEditingController(text: 'ID: ${widget.guardId}');
    _phoneController = TextEditingController(text: widget.initialPhone);
    _emailController = TextEditingController(text: widget.initialEmail);
    _addressController = TextEditingController(text: widget.initialAddress);
    _attendanceActive = widget.initialAttendanceActive;
    _site = widget.initialSite;
    _shift = widget.initialShift;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _guardIdController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const avatarSize = AppDimensions.iconLg * 2.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          borderRadius: AppRadius.lgAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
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
                            color: theme.colorScheme.primary,
                            width: 2,
                          ),
                        ),
                        child: ClipOval(
                          child: widget.avatarUrl != null
                              ? AppNetworkImage(
                                  url: widget.avatarUrl!,
                                  fit: BoxFit.cover,
                                )
                              : ColoredBox(
                                  color: theme
                                      .colorScheme.surfaceContainerHighest,
                                  child: Icon(
                                    Icons.person,
                                    size: AppDimensions.iconLg,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                        ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Material(
                          color: theme.colorScheme.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: widget.onChangePhoto,
                            child: SizedBox(
                              width: AppDimensions.iconMd + AppSpacing.xs,
                              height: AppDimensions.iconMd + AppSpacing.xs,
                              child: Icon(
                                Icons.photo_camera_outlined,
                                size: AppDimensions.iconSm,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.initialName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          widget.initialRole,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ATTENDANCE',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Active personnel can be assigned to shifts',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _attendanceActive,
                      activeColor: theme.colorScheme.primary,
                      onChanged: (value) {
                        setState(() => _attendanceActive = value);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _FieldLabel(text: 'Full Name'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(controller: _nameController),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Guard ID'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(controller: _guardIdController),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Phone Number'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Email Address'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Residential Address'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _addressController,
                maxLines: 3,
                minLines: 3,
                keyboardType: TextInputType.streetAddress,
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Assigned Site'),
              const SizedBox(height: AppSpacing.xs),
              _AppDropdown<String>(
                value: _site,
                hint: 'Select Site',
                items: _sites,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => _site = value);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Shift Rotation'),
              const SizedBox(height: AppSpacing.xs),
              _AppDropdown<String>(
                value: _shift,
                hint: 'Select Shift',
                items: _shifts,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => _shift = value);
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Update Record',
                onPressed: widget.onUpdate,
                icon: Icon(
                  Icons.save_outlined,
                  size: AppDimensions.iconMd,
                  color: theme.colorScheme.onPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: FilledButton(
                  onPressed: widget.onCancel,
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    foregroundColor: theme.colorScheme.onSurface,
                    elevation: 0,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.mdAll,
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _DangerZone(onDeactivate: widget.onDeactivate),
      ],
    );
  }
}

class _DangerZone extends StatelessWidget {
  const _DangerZone({required this.onDeactivate});

  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withOpacity(0.55),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: theme.colorScheme.error.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: theme.colorScheme.error,
                size: AppDimensions.iconMd,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Danger Zone',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Removing this record will archive all associated patrol logs '
            'and remove access from the terminal.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: AppDimensions.buttonHeight,
            child: OutlinedButton(
              onPressed: onDeactivate,
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.mdAll,
                ),
              ),
              child: Text(
                'Deactivate Guard Account',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _AppDropdown<T> extends StatelessWidget {
  const _AppDropdown({
    required this.items,
    required this.onChanged,
    required this.hint,
    this.value,
  });

  final T? value;
  final List<T> items;
  final String hint;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      decoration: const InputDecoration(
        constraints: BoxConstraints(minHeight: AppDimensions.textFieldHeight),
      ),
      hint: Text(
        hint,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text('$item'),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}
