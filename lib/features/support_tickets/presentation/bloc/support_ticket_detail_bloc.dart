import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/domain/usecases/get_support_ticket_detail_use_case.dart';
import 'package:adithya_security_services/features/support_tickets/domain/usecases/reply_support_ticket_use_case.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_ticket_detail_event.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_ticket_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class SupportTicketDetailBloc
    extends Bloc<SupportTicketDetailEvent, SupportTicketDetailState> {
  SupportTicketDetailBloc(
    this._getSupportTicketDetailUseCase,
    this._replySupportTicketUseCase,
  ) : super(const SupportTicketDetailInitial()) {
    on<SupportTicketDetailRequested>(_onRequested);
    on<SupportTicketDetailRefreshed>(_onRefreshed);
    on<SupportTicketReplySubmitted>(_onReplySubmitted);
  }

  final GetSupportTicketDetailUseCase _getSupportTicketDetailUseCase;
  final ReplySupportTicketUseCase _replySupportTicketUseCase;

  int? _ticketId;

  Future<void> _onRequested(
    SupportTicketDetailRequested event,
    Emitter<SupportTicketDetailState> emit,
  ) async {
    _ticketId = event.ticketId;
    emit(const SupportTicketDetailLoading());
    await _load(event.ticketId, emit);
  }

  Future<void> _onRefreshed(
    SupportTicketDetailRefreshed event,
    Emitter<SupportTicketDetailState> emit,
  ) async {
    final ticketId = _ticketId;
    if (ticketId == null) {
      return;
    }
    await _load(ticketId, emit);
  }

  Future<void> _onReplySubmitted(
    SupportTicketReplySubmitted event,
    Emitter<SupportTicketDetailState> emit,
  ) async {
    final current = state;
    if (current is! SupportTicketDetailLoaded) {
      return;
    }
    if (!current.ticket.canReply || current.isReplying) {
      return;
    }

    final message = event.message.trim();
    if (message.isEmpty) {
      emit(
        current.copyWith(replyError: 'Message is required.'),
      );
      return;
    }
    if (message.length > 5000) {
      emit(
        current.copyWith(
          replyError: 'Message must be at most 5000 characters.',
        ),
      );
      return;
    }

    emit(current.copyWith(isReplying: true, clearReplyError: true));

    final result = await _replySupportTicketUseCase.execute(
      ticketId: current.ticket.id,
      message: message,
    );

    switch (result) {
      case Success(:final data):
        emit(SupportTicketDetailLoaded(ticket: data));
      case FailureResult(:final failure):
        emit(
          current.copyWith(
            isReplying: false,
            replyError: failure.message,
          ),
        );
    }
  }

  Future<void> _load(
    int ticketId,
    Emitter<SupportTicketDetailState> emit,
  ) async {
    final result = await _getSupportTicketDetailUseCase.execute(ticketId);
    switch (result) {
      case Success(:final data):
        emit(SupportTicketDetailLoaded(ticket: data));
      case FailureResult(:final failure):
        emit(SupportTicketDetailFailure(failure.message));
    }
  }
}
