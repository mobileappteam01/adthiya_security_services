import 'package:adithya_security_services/app/theme/app_radius.dart';
import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:flutter/material.dart';

/// Chat-style bubble for a ticket message.
class SupportMessageBubble extends StatelessWidget {
  const SupportMessageBubble({
    required this.message,
    super.key,
  });

  final SupportTicketMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAgent = message.isFromAgent;
    final alignment =
        isAgent ? Alignment.centerRight : Alignment.centerLeft;
    final background = isAgent
        ? theme.colorScheme.primary
        : theme.colorScheme.surfaceContainerHighest;
    final foreground =
        isAgent ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            crossAxisAlignment:
                isAgent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                message.senderName,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground.withOpacity(0.85),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                message.body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: foreground,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                _formatDate(message.createdAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground.withOpacity(0.75),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$minute';
  }
}
