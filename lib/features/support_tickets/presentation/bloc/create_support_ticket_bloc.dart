import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/domain/usecases/create_support_ticket_use_case.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_event.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class CreateSupportTicketBloc
    extends Bloc<CreateSupportTicketEvent, CreateSupportTicketState> {
  CreateSupportTicketBloc(this._createSupportTicketUseCase)
      : super(const CreateSupportTicketInitial()) {
    on<CreateSupportTicketSubmitted>(_onSubmitted);
  }

  final CreateSupportTicketUseCase _createSupportTicketUseCase;

  Future<void> _onSubmitted(
    CreateSupportTicketSubmitted event,
    Emitter<CreateSupportTicketState> emit,
  ) async {
    final subject = event.subject.trim();
    final message = event.message.trim();

    if (subject.isEmpty) {
      emit(const CreateSupportTicketFailure('Subject is required.'));
      return;
    }
    if (subject.length > 200) {
      emit(
        const CreateSupportTicketFailure(
          'Subject must be at most 200 characters.',
        ),
      );
      return;
    }
    if (message.isEmpty) {
      emit(const CreateSupportTicketFailure('Message is required.'));
      return;
    }
    if (message.length > 5000) {
      emit(
        const CreateSupportTicketFailure(
          'Message must be at most 5000 characters.',
        ),
      );
      return;
    }

    emit(const CreateSupportTicketSubmitting());
    final result = await _createSupportTicketUseCase.execute(
      subject: subject,
      message: message,
    );
    switch (result) {
      case Success(:final data):
        emit(CreateSupportTicketSuccess(data));
      case FailureResult(:final failure):
        emit(CreateSupportTicketFailure(failure.message));
    }
  }
}
