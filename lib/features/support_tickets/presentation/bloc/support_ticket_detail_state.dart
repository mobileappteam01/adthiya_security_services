import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:equatable/equatable.dart';

sealed class SupportTicketDetailState extends Equatable {
  const SupportTicketDetailState();

  @override
  List<Object?> get props => const [];
}

final class SupportTicketDetailInitial extends SupportTicketDetailState {
  const SupportTicketDetailInitial();
}

final class SupportTicketDetailLoading extends SupportTicketDetailState {
  const SupportTicketDetailLoading();
}

final class SupportTicketDetailLoaded extends SupportTicketDetailState {
  const SupportTicketDetailLoaded({
    required this.ticket,
    this.isReplying = false,
    this.replyError,
  });

  final SupportTicketDetail ticket;
  final bool isReplying;
  final String? replyError;

  SupportTicketDetailLoaded copyWith({
    SupportTicketDetail? ticket,
    bool? isReplying,
    String? replyError,
    bool clearReplyError = false,
  }) {
    return SupportTicketDetailLoaded(
      ticket: ticket ?? this.ticket,
      isReplying: isReplying ?? this.isReplying,
      replyError: clearReplyError ? null : (replyError ?? this.replyError),
    );
  }

  @override
  List<Object?> get props => [ticket, isReplying, replyError];
}

final class SupportTicketDetailFailure extends SupportTicketDetailState {
  const SupportTicketDetailFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
