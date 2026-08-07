import 'package:adithya_security_services/features/support_tickets/data/models/support_ticket_models.dart';

/// Remote contract for agent support ticket APIs.
abstract interface class SupportTicketsRemoteDataSource {
  Future<List<SupportTicketSummaryModel>> getTickets();

  Future<SupportTicketDetailModel> getTicketDetail(int ticketId);

  Future<SupportTicketDetailModel> createTicket({
    required String subject,
    required String message,
  });

  Future<SupportTicketDetailModel> replyToTicket({
    required int ticketId,
    required String message,
  });
}
