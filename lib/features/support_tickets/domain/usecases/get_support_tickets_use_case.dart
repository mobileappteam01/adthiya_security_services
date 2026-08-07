import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:adithya_security_services/features/support_tickets/domain/repositories/support_tickets_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetSupportTicketsUseCase {
  GetSupportTicketsUseCase(this._repository);

  final SupportTicketsRepository _repository;

  Future<Result<List<SupportTicketSummary>>> execute() {
    return _repository.getTickets();
  }
}
