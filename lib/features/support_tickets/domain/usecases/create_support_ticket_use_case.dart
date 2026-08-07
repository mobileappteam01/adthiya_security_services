import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:adithya_security_services/features/support_tickets/domain/repositories/support_tickets_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class CreateSupportTicketUseCase {
  CreateSupportTicketUseCase(this._repository);

  final SupportTicketsRepository _repository;

  Future<Result<SupportTicketDetail>> execute({
    required String subject,
    required String message,
  }) {
    return _repository.createTicket(subject: subject, message: message);
  }
}
