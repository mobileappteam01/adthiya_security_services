import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:equatable/equatable.dart';

/// Shared parsing helpers for support ticket DTOs.
abstract final class SupportTicketJson {
  static SupportTicketStatus readStatus(Object? value) {
    final raw = value?.toString().trim().toLowerCase();
    return raw == 'closed'
        ? SupportTicketStatus.closed
        : SupportTicketStatus.open;
  }

  static SupportSenderType readSenderType(Object? value) {
    final raw = value?.toString().trim().toLowerCase();
    return raw == 'admin'
        ? SupportSenderType.admin
        : SupportSenderType.agent;
  }

  static DateTime readDateTime(Object? value, {required String field}) {
    if (value is String && value.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(value.trim());
      if (parsed != null) {
        return parsed;
      }
    }
    throw FormatException('Invalid DateTime for $field: $value');
  }

  static DateTime? readOptionalDateTime(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is String && value.trim().isEmpty) {
      return null;
    }
    return readDateTime(value, field: 'optional_datetime');
  }

  static int readInt(Object? value, {required String field}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.parse(value);
    }
    throw FormatException('Expected int for $field, got: $value');
  }

  static String readString(Object? value, {required String field}) {
    if (value is String) {
      return value;
    }
    if (value == null) {
      throw FormatException('Expected String for $field, got null');
    }
    return value.toString();
  }

  static Map<String, dynamic> unwrapData(Object? raw) {
    if (raw is! Map) {
      throw const FormatException('Expected JSON object response');
    }
    final map = Map<String, dynamic>.from(raw);
    final data = map['data'];
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return map;
  }

  static List<dynamic> unwrapDataList(Object? raw) {
    if (raw is! Map) {
      throw const FormatException('Expected JSON object response');
    }
    final map = Map<String, dynamic>.from(raw);
    final data = map['data'];
    if (data is List) {
      return data;
    }
    throw const FormatException('Expected data array in tickets response');
  }
}

final class SupportTicketLatestMessageModel extends Equatable {
  const SupportTicketLatestMessageModel({
    required this.body,
    required this.senderType,
    required this.createdAt,
  });

  factory SupportTicketLatestMessageModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketLatestMessageModel(
      body: SupportTicketJson.readString(json['body'], field: 'body'),
      senderType: SupportTicketJson.readSenderType(json['sender_type']),
      createdAt: SupportTicketJson.readDateTime(
        json['created_at'],
        field: 'created_at',
      ),
    );
  }

  final String body;
  final SupportSenderType senderType;
  final DateTime createdAt;

  SupportTicketLatestMessage toEntity() {
    return SupportTicketLatestMessage(
      body: body,
      senderType: senderType,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [body, senderType, createdAt];
}

final class SupportTicketSummaryModel extends Equatable {
  const SupportTicketSummaryModel({
    required this.id,
    required this.subject,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.closedAt,
    this.latestMessage,
  });

  factory SupportTicketSummaryModel.fromJson(Map<String, dynamic> json) {
    final latestRaw = json['latest_message'];
    return SupportTicketSummaryModel(
      id: SupportTicketJson.readInt(json['id'], field: 'id'),
      subject: SupportTicketJson.readString(json['subject'], field: 'subject'),
      status: SupportTicketJson.readStatus(json['status']),
      closedAt: SupportTicketJson.readOptionalDateTime(json['closed_at']),
      createdAt: SupportTicketJson.readDateTime(
        json['created_at'],
        field: 'created_at',
      ),
      updatedAt: SupportTicketJson.readDateTime(
        json['updated_at'],
        field: 'updated_at',
      ),
      latestMessage: latestRaw is Map
          ? SupportTicketLatestMessageModel.fromJson(
              Map<String, dynamic>.from(latestRaw),
            )
          : null,
    );
  }

  final int id;
  final String subject;
  final SupportTicketStatus status;
  final DateTime? closedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SupportTicketLatestMessageModel? latestMessage;

  SupportTicketSummary toEntity() {
    return SupportTicketSummary(
      id: id,
      subject: subject,
      status: status,
      closedAt: closedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      latestMessage: latestMessage?.toEntity(),
    );
  }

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

final class SupportTicketMessageModel extends Equatable {
  const SupportTicketMessageModel({
    required this.id,
    required this.body,
    required this.senderType,
    required this.senderName,
    required this.createdAt,
  });

  factory SupportTicketMessageModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessageModel(
      id: SupportTicketJson.readInt(json['id'], field: 'id'),
      body: SupportTicketJson.readString(json['body'], field: 'body'),
      senderType: SupportTicketJson.readSenderType(json['sender_type']),
      senderName: SupportTicketJson.readString(
        json['sender_name'] ?? 'Unknown',
        field: 'sender_name',
      ),
      createdAt: SupportTicketJson.readDateTime(
        json['created_at'],
        field: 'created_at',
      ),
    );
  }

  final int id;
  final String body;
  final SupportSenderType senderType;
  final String senderName;
  final DateTime createdAt;

  SupportTicketMessage toEntity() {
    return SupportTicketMessage(
      id: id,
      body: body,
      senderType: senderType,
      senderName: senderName,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, body, senderType, senderName, createdAt];
}

final class SupportTicketDetailModel extends Equatable {
  const SupportTicketDetailModel({
    required this.id,
    required this.subject,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
    this.closedAt,
  });

  factory SupportTicketDetailModel.fromJson(Map<String, dynamic> json) {
    final messagesRaw = json['messages'];
    final messages = messagesRaw is List
        ? messagesRaw
            .whereType<Map<dynamic, dynamic>>()
            .map(
              (item) => SupportTicketMessageModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList()
        : const <SupportTicketMessageModel>[];

    return SupportTicketDetailModel(
      id: SupportTicketJson.readInt(json['id'], field: 'id'),
      subject: SupportTicketJson.readString(json['subject'], field: 'subject'),
      status: SupportTicketJson.readStatus(json['status']),
      closedAt: SupportTicketJson.readOptionalDateTime(json['closed_at']),
      createdAt: SupportTicketJson.readDateTime(
        json['created_at'],
        field: 'created_at',
      ),
      updatedAt: SupportTicketJson.readDateTime(
        json['updated_at'],
        field: 'updated_at',
      ),
      messages: messages,
    );
  }

  /// Parses create/detail envelope or nested reply `data.ticket`.
  factory SupportTicketDetailModel.fromResponse(Object? raw) {
    final map = SupportTicketJson.unwrapData(raw);
    final ticket = map['ticket'];
    if (ticket is Map) {
      return SupportTicketDetailModel.fromJson(
        Map<String, dynamic>.from(ticket),
      );
    }
    return SupportTicketDetailModel.fromJson(map);
  }

  final int id;
  final String subject;
  final SupportTicketStatus status;
  final DateTime? closedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SupportTicketMessageModel> messages;

  SupportTicketDetail toEntity() {
    return SupportTicketDetail(
      id: id,
      subject: subject,
      status: status,
      closedAt: closedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      messages: messages.map((item) => item.toEntity()).toList(),
    );
  }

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
