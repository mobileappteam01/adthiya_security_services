import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';

/// Domain port for agent support tickets.
abstract interface class SupportTicketsRepository {
  Future<Result<List<SupportTicketSummary>>> getTickets();

  Future<Result<SupportTicketDetail>> getTicketDetail(int ticketId);

  Future<Result<SupportTicketDetail>> createTicket({
    required String subject,
    required String message,
  });

  Future<Result<SupportTicketDetail>> replyToTicket({
    required int ticketId,
    required String message,
  });
}
