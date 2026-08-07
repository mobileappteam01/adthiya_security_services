import 'package:adithya_security_services/features/support_tickets/data/models/support_ticket_models.dart';
import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SupportTicketSummaryModel', () {
    test('parses list ticket with latest message', () {
      final model = SupportTicketSummaryModel.fromJson(<String, dynamic>{
        'id': 3,
        'subject': 'Attendance not syncing',
        'status': 'open',
        'closed_at': null,
        'created_at': '2026-08-04T10:00:00+05:30',
        'updated_at': '2026-08-04T11:20:00+05:30',
        'latest_message': <String, dynamic>{
          'body': 'Please check Gate A records…',
          'sender_type': 'admin',
          'created_at': '2026-08-04T11:20:00+05:30',
        },
      });

      final entity = model.toEntity();
      expect(entity.id, 3);
      expect(entity.subject, 'Attendance not syncing');
      expect(entity.status, SupportTicketStatus.open);
      expect(entity.isOpen, isTrue);
      expect(entity.latestMessage?.senderType, SupportSenderType.admin);
      expect(entity.latestMessage?.body, contains('Gate A'));
    });

    test('maps closed status', () {
      final model = SupportTicketSummaryModel.fromJson(<String, dynamic>{
        'id': 1,
        'subject': 'Closed ticket',
        'status': 'closed',
        'closed_at': '2026-08-05T09:00:00+05:30',
        'created_at': '2026-08-04T10:00:00+05:30',
        'updated_at': '2026-08-05T09:00:00+05:30',
        'latest_message': null,
      });

      expect(model.toEntity().isClosed, isTrue);
      expect(model.toEntity().closedAt, isNotNull);
    });
  });

  group('SupportTicketDetailModel', () {
    test('parses create/detail envelope with messages', () {
      final model = SupportTicketDetailModel.fromResponse(<String, dynamic>{
        'success': true,
        'message': 'Support ticket created.',
        'data': <String, dynamic>{
          'id': 3,
          'subject': 'Attendance not syncing',
          'status': 'open',
          'closed_at': null,
          'created_at': '2026-08-04T10:00:00+05:30',
          'updated_at': '2026-08-04T10:00:00+05:30',
          'messages': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 1,
              'body': 'I marked present for Suresh but it is not showing.',
              'sender_type': 'agent',
              'sender_name': 'Agent One',
              'created_at': '2026-08-04T10:00:00+05:30',
            },
          ],
        },
      });

      final entity = model.toEntity();
      expect(entity.id, 3);
      expect(entity.messages, hasLength(1));
      expect(entity.messages.first.isFromAgent, isTrue);
      expect(entity.canReply, isTrue);
    });

    test('parses reply response nested ticket object', () {
      final model = SupportTicketDetailModel.fromResponse(<String, dynamic>{
        'success': true,
        'message': 'Reply sent.',
        'data': <String, dynamic>{
          'ticket': <String, dynamic>{
            'id': 3,
            'subject': 'Attendance not syncing',
            'status': 'open',
            'closed_at': null,
            'created_at': '2026-08-04T10:00:00+05:30',
            'updated_at': '2026-08-04T12:00:00+05:30',
            'messages': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 1,
                'body': 'First',
                'sender_type': 'agent',
                'sender_name': 'Agent One',
                'created_at': '2026-08-04T10:00:00+05:30',
              },
              <String, dynamic>{
                'id': 3,
                'body': 'Retried and it is still missing.',
                'sender_type': 'agent',
                'sender_name': 'Agent One',
                'created_at': '2026-08-04T12:00:00+05:30',
              },
            ],
          },
          'message': <String, dynamic>{
            'id': 3,
            'body': 'Retried and it is still missing.',
            'sender_type': 'agent',
            'sender_name': 'Agent One',
            'created_at': '2026-08-04T12:00:00+05:30',
          },
        },
      });

      expect(model.toEntity().messages, hasLength(2));
      expect(model.toEntity().messages.last.body, contains('Retried'));
    });
  });

  group('SupportTicketJson.unwrapDataList', () {
    test('reads data array from list response', () {
      final items = SupportTicketJson.unwrapDataList(<String, dynamic>{
        'success': true,
        'data': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'subject': 'A',
            'status': 'open',
            'created_at': '2026-08-04T10:00:00+05:30',
            'updated_at': '2026-08-04T10:00:00+05:30',
          },
        ],
      });
      expect(items, hasLength(1));
    });
  });
}
