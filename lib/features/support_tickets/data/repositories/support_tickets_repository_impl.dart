import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/data/datasources/support_tickets_remote_datasource.dart';
import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:adithya_security_services/features/support_tickets/domain/repositories/support_tickets_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SupportTicketsRepository)
class SupportTicketsRepositoryImpl implements SupportTicketsRepository {
  SupportTicketsRepositoryImpl(
    this._remoteDataSource,
    this._exceptionMapper,
  );

  final SupportTicketsRemoteDataSource _remoteDataSource;
  final ExceptionMapper _exceptionMapper;

  @override
  Future<Result<List<SupportTicketSummary>>> getTickets() {
    return _exceptionMapper.runGuarded(() async {
      final models = await _remoteDataSource.getTickets();
      return models.map((item) => item.toEntity()).toList();
    });
  }

  @override
  Future<Result<SupportTicketDetail>> getTicketDetail(int ticketId) {
    return _exceptionMapper.runGuarded(() async {
      final model = await _remoteDataSource.getTicketDetail(ticketId);
      return model.toEntity();
    });
  }

  @override
  Future<Result<SupportTicketDetail>> createTicket({
    required String subject,
    required String message,
  }) {
    return _exceptionMapper.runGuarded(() async {
      final model = await _remoteDataSource.createTicket(
        subject: subject,
        message: message,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Result<SupportTicketDetail>> replyToTicket({
    required int ticketId,
    required String message,
  }) {
    return _exceptionMapper.runGuarded(() async {
      final model = await _remoteDataSource.replyToTicket(
        ticketId: ticketId,
        message: message,
      );
      return model.toEntity();
    });
  }
}
