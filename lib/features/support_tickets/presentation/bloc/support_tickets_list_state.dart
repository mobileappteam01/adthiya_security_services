import 'package:adithya_security_services/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:equatable/equatable.dart';

sealed class SupportTicketsListState extends Equatable {
  const SupportTicketsListState();

  @override
  List<Object?> get props => const [];
}

final class SupportTicketsListInitial extends SupportTicketsListState {
  const SupportTicketsListInitial();
}

final class SupportTicketsListLoading extends SupportTicketsListState {
  const SupportTicketsListLoading();
}

final class SupportTicketsListLoaded extends SupportTicketsListState {
  const SupportTicketsListLoaded({
    required this.tickets,
    this.isRefreshing = false,
  });

  final List<SupportTicketSummary> tickets;
  final bool isRefreshing;

  SupportTicketsListLoaded copyWith({
    List<SupportTicketSummary>? tickets,
    bool? isRefreshing,
  }) {
    return SupportTicketsListLoaded(
      tickets: tickets ?? this.tickets,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [tickets, isRefreshing];
}

final class SupportTicketsListFailure extends SupportTicketsListState {
  const SupportTicketsListFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
