import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/guards/presentation/widgets/identity_photo_uploader.dart';
import 'package:adithya_security_services/shared/widgets/app_card.dart';
import 'package:adithya_security_services/shared/widgets/app_text_field.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:adithya_security_services/shared/widgets/secondary_button.dart';
import 'package:flutter/material.dart';

/// Add-guard form body — local UI state only (no Bloc / API).
class AddGuardForm extends StatefulWidget {
  const AddGuardForm({
    required this.onSave,
    required this.onCancel,
    required this.onUploadPhoto,
    super.key,
  });

  final VoidCallback onSave;
  final VoidCallback onCancel;
  final VoidCallback onUploadPhoto;

  @override
  State<AddGuardForm> createState() => _AddGuardFormState();
}

class _AddGuardFormState extends State<AddGuardForm> {
  final _fullNameController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _joiningDateController = TextEditingController();
  final _addressController = TextEditingController();
  final _emergencyController = TextEditingController();

  bool _isActive = true;
  String _salaryType = 'Hourly';
  String? _site;
  String? _shift;

  static const _salaryTypes = ['Hourly', 'Daily', 'Monthly'];
  static const _sites = ['West Gate', 'Lobby A', 'East Wing', 'Parking Level B'];
  static const _shifts = [
    'Day Guard (08:00 - 18:00)',
    'Night Guard (22:00 - 06:00)',
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _employeeIdController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _joiningDateController.dispose();
    _addressController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }

  Future<void> _pickJoiningDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null) {
      return;
    }
    final month = picked.month.toString().padLeft(2, '0');
    final day = picked.day.toString().padLeft(2, '0');
    setState(() {
      _joiningDateController.text = '$month/$day/${picked.year}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Add New Guard',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Register a new security personnel into the SecureGuard system. '
          'Ensure all mandatory identification and contact details are accurate.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _SectionCard(
          title: 'IDENTITY PHOTO',
          child: IdentityPhotoUploader(onTap: widget.onUploadPhoto),
        ),
        const SizedBox(height: AppSpacing.md),
        _SectionCard(
          title: 'DEPLOYMENT STATUS',
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Personnel Status',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Switch.adaptive(
                value: _isActive,
                activeColor: theme.colorScheme.primary,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                _isActive ? 'Active' : 'Inactive',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _SectionCard(
          title: 'CORE INFORMATION',
          titleIcon: Icons.change_history,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _FieldLabel(text: 'Full Name', required: true),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _fullNameController,
                hint: 'Marcus Thorne',
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Employee ID', required: true),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _employeeIdController,
                hint: 'ID-SG-0020',
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Phone Number'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _phoneController,
                hint: '+1 (555) 012-3456',
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Email Address'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _emailController,
                hint: 'm.thorne@secureguard.com',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Date of Joining'),
              const SizedBox(height: AppSpacing.xs),
              GestureDetector(
                onTap: _pickJoiningDate,
                child: AbsorbPointer(
                  child: AppTextField(
                    controller: _joiningDateController,
                    hint: 'mm/dd/yyyy',
                    suffix: Icon(
                      Icons.calendar_today_outlined,
                      color: theme.colorScheme.onSurfaceVariant,
                      size: AppDimensions.iconMd,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Salary Type'),
              const SizedBox(height: AppSpacing.xs),
              _AppDropdown<String>(
                value: _salaryType,
                hint: 'Select salary type',
                items: _salaryTypes,
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => _salaryType = value);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Residential Address'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _addressController,
                hint: '821 Skyline View, Apt 4B,\nEmerald City, EC 90210',
                maxLines: 3,
                minLines: 3,
                keyboardType: TextInputType.streetAddress,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _SectionCard(
          title: 'DEPLOYMENT DETAILS',
          titleIcon: Icons.apps_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _FieldLabel(text: 'Assign Site'),
              const SizedBox(height: AppSpacing.xs),
              _AppDropdown<String>(
                value: _site,
                hint: 'Select Site',
                items: _sites,
                onChanged: (value) => setState(() => _site = value),
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Assign Shift'),
              const SizedBox(height: AppSpacing.xs),
              _AppDropdown<String>(
                value: _shift,
                hint: 'Select Shift',
                items: _shifts,
                onChanged: (value) => setState(() => _shift = value),
              ),
              const SizedBox(height: AppSpacing.md),
              const _FieldLabel(text: 'Emergency Contact'),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                controller: _emergencyController,
                hint: 'Name / Relationship / Phone',
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Save Personnel Record',
          onPressed: widget.onSave,
        ),
        const SizedBox(height: AppSpacing.sm),
        SecondaryButton(
          label: 'Cancel',
          onPressed: widget.onCancel,
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.titleIcon,
  });

  final String title;
  final Widget child;
  final IconData? titleIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      borderRadius: AppRadius.lgAll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (titleIcon != null) ...[
                Icon(
                  titleIcon,
                  size: AppDimensions.iconSm,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.text,
    this.required = false,
  });

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text.rich(
      TextSpan(
        text: text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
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
