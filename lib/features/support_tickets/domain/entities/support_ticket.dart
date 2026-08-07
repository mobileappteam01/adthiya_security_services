import 'package:equatable/equatable.dart';

enum SupportTicketStatus { open, closed }

enum SupportSenderType { agent, admin }

/// Preview of the most recent message on a ticket list item.
final class SupportTicketLatestMessage extends Equatable {
  const SupportTicketLatestMessage({
    required this.body,
    required this.senderType,
    required this.createdAt,
  });

  final String body;
  final SupportSenderType senderType;
  final DateTime createdAt;

  @override
  List<Object?> get props => [body, senderType, createdAt];
}

/// Ticket row returned by `GET /tickets`.
final class SupportTicketSummary extends Equatable {
  const SupportTicketSummary({
    required this.id,
    required this.subject,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.closedAt,
    this.latestMessage,
  });

  final int id;
  final String subject;
  final SupportTicketStatus status;
  final DateTime? closedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SupportTicketLatestMessage? latestMessage;

  bool get isOpen => status == SupportTicketStatus.open;
  bool get isClosed => status == SupportTicketStatus.closed;

  @override
  List<Object?> get props => [
        id,
        subject,
        status,
        closedAt,
        createdAt,
        updatedAt,
        latestMessage,
      ];
}

/// A single message in a ticket thread.
final class SupportTicketMessage extends Equatable {
  const SupportTicketMessage({
    required this.id,
    required this.body,
    required this.senderType,
    required this.senderName,
    required this.createdAt,
  });

  final int id;
  final String body;
  final SupportSenderType senderType;
  final String senderName;
  final DateTime createdAt;

  bool get isFromAgent => senderType == SupportSenderType.agent;

  @override
  List<Object?> get props => [id, body, senderType, senderName, createdAt];
}

/// Full ticket returned by detail / create / reply endpoints.
final class SupportTicketDetail extends Equatable {
  const SupportTicketDetail({
    required this.id,
    required this.subject,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
    this.closedAt,
  });

  final int id;
  final String subject;
  final SupportTicketStatus status;
  final DateTime? closedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SupportTicketMessage> messages;

  bool get isOpen => status == SupportTicketStatus.open;
  bool get canReply => isOpen;

  @override
  List<Object?> get props => [
        id,
        subject,
        status,
        closedAt,
        createdAt,
        updatedAt,
        messages,
      ];
}
