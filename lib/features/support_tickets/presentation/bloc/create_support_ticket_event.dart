import 'package:equatable/equatable.dart';

sealed class CreateSupportTicketEvent extends Equatable {
  const CreateSupportTicketEvent();

  @override
  List<Object?> get props => const [];
}

final class CreateSupportTicketSubmitted extends CreateSupportTicketEvent {
  const CreateSupportTicketSubmitted({
    required this.subject,
    required this.message,
  });

  final String subject;
  final String message;

  @override
  List<Object?> get props => [subject, message];
}
