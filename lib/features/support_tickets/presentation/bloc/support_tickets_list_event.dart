import 'package:equatable/equatable.dart';

sealed class SupportTicketsListEvent extends Equatable {
  const SupportTicketsListEvent();

  @override
  List<Object?> get props => const [];
}

final class SupportTicketsListRequested extends SupportTicketsListEvent {
  const SupportTicketsListRequested();
}

final class SupportTicketsListRefreshed extends SupportTicketsListEvent {
  const SupportTicketsListRefreshed();
}
