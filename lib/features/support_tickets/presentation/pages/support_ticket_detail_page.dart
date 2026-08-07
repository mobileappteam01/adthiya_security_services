import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_ticket_detail_bloc.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_ticket_detail_event.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_ticket_detail_state.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/widgets/support_message_bubble.dart';
import 'package:adithya_security_services/shared/widgets/app_loader.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:adithya_security_services/shared/widgets/app_text_field.dart';
import 'package:adithya_security_services/shared/widgets/error_view.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Ticket thread with reply composer for open tickets.
class SupportTicketDetailPage extends StatefulWidget {
  const SupportTicketDetailPage({
    required this.ticketId,
    super.key,
    this.detailBloc,
  });

  final int ticketId;
  final SupportTicketDetailBloc? detailBloc;

  @override
  State<SupportTicketDetailPage> createState() =>
      _SupportTicketDetailPageState();
}

class _SupportTicketDetailPageState extends State<SupportTicketDetailPage> {
  late final SupportTicketDetailBloc _bloc;
  late final bool _ownsBloc;
  final _replyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.detailBloc == null;
    _bloc = widget.detailBloc ?? getIt<SupportTicketDetailBloc>();
    _bloc.add(SupportTicketDetailRequested(widget.ticketId));
  }

  @override
  void dispose() {
    _replyController.dispose();
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
  }

  void _submitReply() {
    _bloc.add(SupportTicketReplySubmitted(_replyController.text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = AppResponsive.pagePaddingOf(context);

    return BlocProvider.value(
      value: _bloc,
      child: BlocListener<SupportTicketDetailBloc, SupportTicketDetailState>(
        listenWhen: (previous, current) {
          return previous is SupportTicketDetailLoaded &&
              previous.isReplying &&
              current is SupportTicketDetailLoaded &&
              !current.isReplying &&
              current.replyError == null;
        },
        listener: (context, state) {
          _replyController.clear();
        },
        child: AppScaffold(
          title: 'Ticket #${widget.ticketId}',
          body: SafeArea(
            child:
                BlocBuilder<SupportTicketDetailBloc, SupportTicketDetailState>(
              builder: (context, state) {
                return switch (state) {
                  SupportTicketDetailInitial() ||
                  SupportTicketDetailLoading() =>
                    const Center(
                      child: AppLoader(message: 'Loading ticket...'),
                    ),
                  SupportTicketDetailFailure(:final message) => ErrorView(
                      message: message,
                      onRetry: () => _bloc.add(
                        SupportTicketDetailRequested(widget.ticketId),
                      ),
                    ),
                  SupportTicketDetailLoaded(
                    :final ticket,
                    :final isReplying,
                    :final replyError,
                  ) =>
                    Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              _bloc.add(const SupportTicketDetailRefreshed());
                              await _bloc.stream.firstWhere(
                                (next) => next is SupportTicketDetailLoaded,
                              );
                            },
                            child: ListView(
                              padding: EdgeInsets.fromLTRB(
                                pad,
                                AppSpacing.md,
                                pad,
                                AppSpacing.md,
                              ),
                              children: [
                                Text(
                                  ticket.subject,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  ticket.isOpen
                                      ? 'Status: Open'
                                      : 'Status: Closed — replies are disabled',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                ...ticket.messages.map(
                                  (message) =>
                                      SupportMessageBubble(message: message),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (ticket.canReply)
                          Material(
                            elevation: 6,
                            color: theme.colorScheme.surface,
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                pad,
                                AppSpacing.sm,
                                pad,
                                AppSpacing.md,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AppTextField(
                                    controller: _replyController,
                                    label: 'Reply',
                                    hint: 'Write your reply…',
                                    enabled: !isReplying,
                                    maxLines: 3,
                                  ),
                                  if (replyError != null) ...[
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      replyError,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.error,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.sm),
                                  PrimaryButton(
                                    label: 'Send Reply',
                                    onPressed: isReplying ? null : _submitReply,
                                    isLoading: isReplying,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                };
              },
            ),
          ),
        ),
      ),
    );
  }
}
