import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:equatable/equatable.dart';

sealed class CreateSupportTicketState extends Equatable {
  const CreateSupportTicketState();

  @override
  List<Object?> get props => const [];
}

final class CreateSupportTicketInitial extends CreateSupportTicketState {
  const CreateSupportTicketInitial();
}

final class CreateSupportTicketSubmitting extends CreateSupportTicketState {
  const CreateSupportTicketSubmitting();
}

final class CreateSupportTicketSuccess extends CreateSupportTicketState {
  const CreateSupportTicketSuccess(this.ticket);

  final SupportTicketDetail ticket;

  @override
  List<Object?> get props => [ticket];
}

final class CreateSupportTicketFailure extends CreateSupportTicketState {
  const CreateSupportTicketFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
