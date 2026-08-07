import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/support_tickets/domain/usecases/get_support_tickets_use_case.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_tickets_list_event.dart';
import 'package:adithya_security_services/features/support_tickets/presentation/bloc/support_tickets_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class SupportTicketsListBloc
    extends Bloc<SupportTicketsListEvent, SupportTicketsListState> {
  SupportTicketsListBloc(this._getSupportTicketsUseCase)
      : super(const SupportTicketsListInitial()) {
    on<SupportTicketsListRequested>(_onRequested);
    on<SupportTicketsListRefreshed>(_onRefreshed);
  }

  final GetSupportTicketsUseCase _getSupportTicketsUseCase;

  Future<void> _onRequested(
    SupportTicketsListRequested event,
    Emitter<SupportTicketsListState> emit,
  ) async {
    emit(const SupportTicketsListLoading());
    await _load(emit);
  }

  Future<void> _onRefreshed(
    SupportTicketsListRefreshed event,
    Emitter<SupportTicketsListState> emit,
  ) async {
    final current = state;
    if (current is SupportTicketsListLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const SupportTicketsListLoading());
    }
    await _load(emit);
  }

  Future<void> _load(Emitter<SupportTicketsListState> emit) async {
    final result = await _getSupportTicketsUseCase.execute();
    switch (result) {
      case Success(:final data):
        emit(SupportTicketsListLoaded(tickets: data));
      case FailureResult(:final failure):
        emit(SupportTicketsListFailure(failure.message));
    }
  }
}
