import 'package:adithya_security_services/core/error/exceptions/network_exception.dart';
import 'package:adithya_security_services/core/error/mapper/exception_mapper.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/data/datasources/support_tickets_remote_datasource.dart';
import 'package:adithya_security_services/features/support_tickets/data/models/support_ticket_models.dart';
import 'package:adithya_security_services/features/support_tickets/data/repositories/support_tickets_repository_impl.dart';
import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRemoteDataSource implements SupportTicketsRemoteDataSource {
  List<SupportTicketSummaryModel> tickets = const [];
  SupportTicketDetailModel? detail;
  Object? errorToThrow;

  @override
  Future<SupportTicketDetailModel> createTicket({
    required String subject,
    required String message,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return detail!;
  }

  @override
  Future<SupportTicketDetailModel> getTicketDetail(int ticketId) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return detail!;
  }

  @override
  Future<List<SupportTicketSummaryModel>> getTickets() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return tickets;
  }

  @override
  Future<SupportTicketDetailModel> replyToTicket({
    required int ticketId,
    required String message,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return detail!;
  }
}

void main() {
  late _FakeRemoteDataSource remote;
  late SupportTicketsRepositoryImpl repository;

  setUp(() {
    remote = _FakeRemoteDataSource();
    repository = SupportTicketsRepositoryImpl(remote, ExceptionMapper());
  });

  test('getTickets maps models to entities', () async {
    remote.tickets = [
      SupportTicketSummaryModel.fromJson(<String, dynamic>{
        'id': 3,
        'subject': 'Attendance not syncing',
        'status': 'open',
        'closed_at': null,
        'created_at': '2026-08-04T10:00:00+05:30',
        'updated_at': '2026-08-04T11:20:00+05:30',
        'latest_message': null,
      }),
    ];

    final result = await repository.getTickets();
    expect(result, isA<Success<List<SupportTicketSummary>>>());
    final data = (result as Success<List<SupportTicketSummary>>).data;
    expect(data.single.id, 3);
    expect(data.single.status, SupportTicketStatus.open);
  });

  test('replyToTicket maps closed-ticket network error to failure', () async {
    remote.errorToThrow = const NetworkException(
      message: 'Ticket is closed',
      code: 'http_422',
      statusCode: 422,
    );

    final result = await repository.replyToTicket(
      ticketId: 3,
      message: 'Still broken',
    );

    expect(result, isA<FailureResult<SupportTicketDetail>>());
    expect(
      (result as FailureResult<SupportTicketDetail>).failure.message,
      'Ticket is closed',
    );
  });

  test('createTicket returns detail entity', () async {
    remote.detail = SupportTicketDetailModel.fromJson(<String, dynamic>{
      'id': 3,
      'subject': 'Attendance not syncing',
      'status': 'open',
      'closed_at': null,
      'created_at': '2026-08-04T10:00:00+05:30',
      'updated_at': '2026-08-04T10:00:00+05:30',
      'messages': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'body': 'Hello',
          'sender_type': 'agent',
          'sender_name': 'Agent One',
          'created_at': '2026-08-04T10:00:00+05:30',
        },
      ],
    });

    final result = await repository.createTicket(
      subject: 'Attendance not syncing',
      message: 'Hello',
    );

    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull?.messages.single.body, 'Hello');
  });
}
