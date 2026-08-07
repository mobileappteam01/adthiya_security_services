import 'package:equatable/equatable.dart';

sealed class SupportTicketDetailEvent extends Equatable {
  const SupportTicketDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class SupportTicketDetailRequested extends SupportTicketDetailEvent {
  const SupportTicketDetailRequested(this.ticketId);

  final int ticketId;

  @override
  List<Object?> get props => [ticketId];
}

final class SupportTicketDetailRefreshed extends SupportTicketDetailEvent {
  const SupportTicketDetailRefreshed();
}

final class SupportTicketReplySubmitted extends SupportTicketDetailEvent {
  const SupportTicketReplySubmitted(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
