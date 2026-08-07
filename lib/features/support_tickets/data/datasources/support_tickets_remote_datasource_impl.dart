import 'package:adithya_security_services/core/error/exceptions/network_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unauthorized_exception.dart';
import 'package:adithya_security_services/core/error/exceptions/unknown_exception.dart';
import 'package:adithya_security_services/core/network/dio_client.dart';
import 'package:adithya_security_services/features/support_tickets/data/datasources/support_tickets_remote_datasource.dart';
import 'package:adithya_security_services/features/support_tickets/data/models/support_ticket_models.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Canonical Support Tickets API paths (relative to [AppConfig.baseUrl]).
abstract final class SupportTicketsApiPaths {
  static const String tickets = 'tickets';

  static String ticketDetail(int ticketId) => 'tickets/$ticketId';

  static String ticketMessages(int ticketId) => 'tickets/$ticketId/messages';
}

@LazySingleton(as: SupportTicketsRemoteDataSource)
class SupportTicketsRemoteDataSourceImpl
    implements SupportTicketsRemoteDataSource {
  SupportTicketsRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<SupportTicketSummaryModel>> getTickets() async {
    try {
      final response = await _dioClient.get<dynamic>(
        SupportTicketsApiPaths.tickets,
      );
      final items = SupportTicketJson.unwrapDataList(response.data);
      return items
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (item) => SupportTicketSummaryModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid tickets list response format',
        code: 'tickets_parse_error',
        cause: error,
      );
    }
  }

  @override
  Future<SupportTicketDetailModel> getTicketDetail(int ticketId) async {
    try {
      final response = await _dioClient.get<dynamic>(
        SupportTicketsApiPaths.ticketDetail(ticketId),
      );
      return SupportTicketDetailModel.fromResponse(response.data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid ticket detail response format',
        code: 'ticket_detail_parse_error',
        cause: error,
      );
    }
  }

  @override
  Future<SupportTicketDetailModel> createTicket({
    required String subject,
    required String message,
  }) async {
    try {
      final response = await _dioClient.post<dynamic>(
        SupportTicketsApiPaths.tickets,
        data: <String, dynamic>{
          'subject': subject,
          'message': message,
        },
      );
      return SupportTicketDetailModel.fromResponse(response.data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid create ticket response format',
        code: 'create_ticket_parse_error',
        cause: error,
      );
    }
  }

  @override
  Future<SupportTicketDetailModel> replyToTicket({
    required int ticketId,
    required String message,
  }) async {
    try {
      final response = await _dioClient.post<dynamic>(
        SupportTicketsApiPaths.ticketMessages(ticketId),
        data: <String, dynamic>{
          'message': message,
        },
      );
      return SupportTicketDetailModel.fromResponse(response.data);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on FormatException catch (error) {
      throw UnknownException(
        message: 'Invalid reply ticket response format',
        code: 'reply_ticket_parse_error',
        cause: error,
      );
    }
  }

  Never _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = _responseMessage(error) ?? error.message ?? 'Network error';

    if (statusCode == 401 || statusCode == 403) {
      throw UnauthorizedException(
        message: message,
        code: statusCode != null ? 'http_$statusCode' : error.type.name,
        statusCode: statusCode,
        cause: error,
      );
    }

    throw NetworkException(
      message: message,
      code: statusCode != null ? 'http_$statusCode' : error.type.name,
      statusCode: statusCode,
      cause: error,
    );
  }

  String? _responseMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'] ?? data['error'] ?? data['detail'];
      if (message != null) {
        return message.toString();
      }
    }
    if (data is String && data.trim().isNotEmpty) {
      return data;
    }
    return null;
  }
}
