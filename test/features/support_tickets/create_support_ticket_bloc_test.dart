import 'package:adithya_security_services/core/error/failures/network_failure.dart';
import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:adithya_security_services/features/support_tickets/domain/repositories/support_tickets_repository.dart';
import 'package:adithya_security_services/features/support_tickets/domain/usecases/create_support_ticket_use_case.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_bloc.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_event.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/create_support_ticket_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSupportTicketsRepository implements SupportTicketsRepository {
  _FakeSupportTicketsRepository({this.onCreate});

  Future<Result<SupportTicketDetail>> Function({
    required String subject,
    required String message,
  })? onCreate;

  int createCalls = 0;

  @override
  Future<Result<SupportTicketDetail>> createTicket({
    required String subject,
    required String message,
  }) {
    createCalls += 1;
    return onCreate!(subject: subject, message: message);
  }

  @override
  Future<Result<List<SupportTicketSummary>>> getTickets() {
    throw UnimplementedError();
  }

  @override
  Future<Result<SupportTicketDetail>> getTicketDetail(int ticketId) {
    throw UnimplementedError();
  }

  @override
  Future<Result<SupportTicketDetail>> replyToTicket({
    required int ticketId,
    required String message,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  SupportTicketDetail sampleTicket() {
    return SupportTicketDetail(
      id: 9,
      subject: 'Test',
      status: SupportTicketStatus.open,
      createdAt: DateTime.parse('2026-08-04T10:00:00+05:30'),
      updatedAt: DateTime.parse('2026-08-04T10:00:00+05:30'),
      messages: const [],
    );
  }

  test('rejects empty subject without calling API', () async {
    final repository = _FakeSupportTicketsRepository(
      onCreate: ({required subject, required message}) async {
        return Success(sampleTicket());
      },
    );
    final bloc = CreateSupportTicketBloc(
      CreateSupportTicketUseCase(repository),
    );

    bloc.add(
      const CreateSupportTicketSubmitted(subject: '  ', message: 'Hello'),
    );
    await expectLater(
      bloc.stream,
      emits(
        isA<CreateSupportTicketFailure>().having(
          (state) => state.message,
          'message',
          'Subject is required.',
        ),
      ),
    );
    expect(repository.createCalls, 0);
    await bloc.close();
  });

  test('emits success when use case succeeds', () async {
    final ticket = sampleTicket();
    final repository = _FakeSupportTicketsRepository(
      onCreate: ({required subject, required message}) async {
        expect(subject, 'Attendance');
        expect(message, 'Details here');
        return Success(ticket);
      },
    );
    final bloc = CreateSupportTicketBloc(
      CreateSupportTicketUseCase(repository),
    );

    bloc.add(
      const CreateSupportTicketSubmitted(
        subject: 'Attendance',
        message: 'Details here',
      ),
    );

    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<CreateSupportTicketSubmitting>(),
        isA<CreateSupportTicketSuccess>().having(
          (state) => state.ticket.id,
          'ticket.id',
          9,
        ),
      ]),
    );
    expect(repository.createCalls, 1);
    await bloc.close();
  });

  test('emits failure when use case fails', () async {
    final repository = _FakeSupportTicketsRepository(
      onCreate: ({required subject, required message}) async {
        return const FailureResult(
          NetworkFailure(message: 'Ticket is closed', code: 'http_422'),
        );
      },
    );
    final bloc = CreateSupportTicketBloc(
      CreateSupportTicketUseCase(repository),
    );

    bloc.add(
      const CreateSupportTicketSubmitted(
        subject: 'Attendance',
        message: 'Details here',
      ),
    );

    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<CreateSupportTicketSubmitting>(),
        isA<CreateSupportTicketFailure>().having(
          (state) => state.message,
          'message',
          'Ticket is closed',
        ),
      ]),
    );
    await bloc.close();
  });
}
