import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:flutter/material.dart';

/// Reusable text input aligned with the design system.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.errorText,
    this.prefix,
    this.suffix,
    this.enabled = true,
    this.isLoading = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.minLines,
    this.autofillHints,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? errorText;
  final Widget? prefix;
  final Widget? suffix;
  final bool enabled;
  final bool isLoading;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? maxLines;
  final int? minLines;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    var effectiveSuffix = suffix;
    if (isLoading) {
      effectiveSuffix = Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: AppLoader(
          size: AppLoaderSize.sm,
          strokeWidth: 2,
          color: theme.colorScheme.primary,
        ),
      );
    }

    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled && !isLoading,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      maxLines: maxLines,
      minLines: minLines,
      autofillHints: autofillHints,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixIcon: prefix,
        suffixIcon: effectiveSuffix,
        constraints: const BoxConstraints(
          minHeight: AppDimensions.textFieldHeight,
        ),
      ),
    );
  }
}
