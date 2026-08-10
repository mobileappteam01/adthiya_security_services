import 'package:adithya_security_services/app/theme/app_dimensions.dart';
import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/app_update/domain/entities/app_update_config.dart';
import 'package:adithya_security_services/shared/widgets/app_network_image.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:adithya_security_services/shared/widgets/secondary_button.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows the app-update dialog.
///
/// Force updates are non-dismissible and hide the ignore action.
/// Optional updates can be closed via barrier, system back, or Later.
Future<void> showAppUpdateDialog(
  BuildContext context, {
  required AppUpdatePrompt prompt,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !prompt.isForceUpdate,
    builder: (dialogContext) {
      return AppUpdateDialog(prompt: prompt);
    },
  );
}

class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({
    required this.prompt,
    super.key,
    this.onLaunchStore,
  });

  final AppUpdatePrompt prompt;

  /// Override for tests; defaults to launching [AppUpdateConfig.effectiveStoreUrl].
  final Future<void> Function(String url)? onLaunchStore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = prompt.config;
    final force = prompt.isForceUpdate;

    return PopScope(
      canPop: !force,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.dialogMaxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SingleChildScrollView(
              child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (config.imageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: AppNetworkImage(
                        url: config.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.system_update_alt_rounded,
                            size: AppDimensions.iconLg,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ] else ...[
                  Icon(
                    Icons.system_update_alt_rounded,
                    size: AppDimensions.iconLg + AppSpacing.sm,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(
                  config.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  config.description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'v${prompt.currentVersion} → v${config.version}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: config.submitText,
                  onPressed: () => _onUpdatePressed(context),
                ),
                if (!force) ...[
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: config.ignoreText,
                    onPressed: () => Navigator.of(context).pop(),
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

  Future<void> _onUpdatePressed(BuildContext context) async {
    final url = prompt.config.effectiveStoreUrl;
    if (url == null || url.isEmpty) {
      return;
    }

    if (onLaunchStore != null) {
      await onLaunchStore!(url);
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri == null) {
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
