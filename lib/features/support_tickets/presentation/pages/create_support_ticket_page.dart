import 'package:adithya_security_services/app/theme/app_spacing.dart';
import 'package:adithya_security_services/core/di/injection.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_bloc.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_event.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_state.dart';
import 'package:adithya_security_services/shared/widgets/app_responsive.dart';
import 'package:adithya_security_services/shared/widgets/app_scaffold.dart';
import 'package:adithya_security_services/shared/widgets/app_text_field.dart';
import 'package:adithya_security_services/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Form to create a support ticket (`POST /tickets`).
class CreateSupportTicketPage extends StatefulWidget {
  const CreateSupportTicketPage({
    required this.onCreated,
    super.key,
    this.createBloc,
  });

  final ValueChanged<int> onCreated;
  final CreateSupportTicketBloc? createBloc;

  @override
  State<CreateSupportTicketPage> createState() =>
      _CreateSupportTicketPageState();
}

class _CreateSupportTicketPageState extends State<CreateSupportTicketPage> {
  late final CreateSupportTicketBloc _bloc;
  late final bool _ownsBloc;
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ownsBloc = widget.createBloc == null;
    _bloc = widget.createBloc ?? getIt<CreateSupportTicketBloc>();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
  }

  void _submit() {
    _bloc.add(
      CreateSupportTicketSubmitted(
        subject: _subjectController.text,
        message: _messageController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad = AppResponsive.pagePaddingOf(context);

    return BlocProvider.value(
      value: _bloc,
      child: BlocListener<CreateSupportTicketBloc, CreateSupportTicketState>(
        listener: (context, state) {
          if (state is CreateSupportTicketSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Support ticket created.')),
            );
            widget.onCreated(state.ticket.id);
          }
        },
        child: AppScaffold(
          title: 'Create Support Ticket',
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                pad,
                AppSpacing.md,
                pad,
                AppSpacing.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: AppResponsive.contentMaxWidthOf(context),
                  ),
                  child: BlocBuilder<CreateSupportTicketBloc,
                      CreateSupportTicketState>(
                    builder: (context, state) {
                      final isSubmitting =
                          state is CreateSupportTicketSubmitting;
                      final errorMessage = state is CreateSupportTicketFailure
                          ? state.message
                          : null;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Describe your issue. Our team will respond on this ticket.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppTextField(
                            controller: _subjectController,
                            label: 'Subject',
                            hint: 'e.g. Attendance not syncing',
                            enabled: !isSubmitting,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppTextField(
                            controller: _messageController,
                            label: 'Message',
                            hint: 'Share details about the issue…',
                            enabled: !isSubmitting,
                            maxLines: 6,
                            textInputAction: TextInputAction.newline,
                          ),
                          if (errorMessage != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              errorMessage,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          PrimaryButton(
                            label: 'Submit Ticket',
                            onPressed: isSubmitting ? null : _submit,
                            isLoading: isSubmitting,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
