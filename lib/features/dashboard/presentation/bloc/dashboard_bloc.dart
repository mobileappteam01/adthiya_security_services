import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/dashboard/domain/usecases/get_dashboard_use_case.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:adithya_security_services/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._getDashboardUseCase) : super(const DashboardInitial()) {
    on<DashboardRequested>(_onRequested);
    on<DashboardRefreshed>(_onRefreshed);
  }

  final GetDashboardUseCase _getDashboardUseCase;

  Future<void> _onRequested(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    await _load(emit);
  }

  Future<void> _onRefreshed(
    DashboardRefreshed event,
    Emitter<DashboardState> emit,
  ) async {
    final current = state;
    if (current is DashboardLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const DashboardLoading());
    }
    await _load(emit);
  }

  Future<void> _load(Emitter<DashboardState> emit) async {
    final result = await _getDashboardUseCase.execute();
    switch (result) {
      case Success(:final data):
        if (data.isEmpty) {
          emit(const DashboardEmpty());
        } else {
          emit(DashboardLoaded(data));
        }
      case FailureResult(:final failure):
        emit(DashboardFailure(failure.message));
    }
  }
}
