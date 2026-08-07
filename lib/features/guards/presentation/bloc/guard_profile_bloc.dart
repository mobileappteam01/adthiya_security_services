import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/get_guard_employee_detail_use_case.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guard_profile_event.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guard_profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class GuardProfileBloc extends Bloc<GuardProfileEvent, GuardProfileState> {
  GuardProfileBloc(this._getGuardEmployeeDetailUseCase)
      : super(const GuardProfileInitial()) {
    on<GuardProfileRequested>(_onRequested);
    on<GuardProfileRefreshed>(_onRefreshed);
  }

  final GetGuardEmployeeDetailUseCase _getGuardEmployeeDetailUseCase;
  int? _employeeId;

  Future<void> _onRequested(
    GuardProfileRequested event,
    Emitter<GuardProfileState> emit,
  ) async {
    _employeeId = event.employeeId;
    emit(const GuardProfileLoading());
    await _load(event.employeeId, emit);
  }

  Future<void> _onRefreshed(
    GuardProfileRefreshed event,
    Emitter<GuardProfileState> emit,
  ) async {
    final id = _employeeId;
    if (id == null) {
      return;
    }
    emit(const GuardProfileLoading());
    await _load(id, emit);
  }

  Future<void> _load(int employeeId, Emitter<GuardProfileState> emit) async {
    final result = await _getGuardEmployeeDetailUseCase.execute(employeeId);
    switch (result) {
      case Success(:final data):
        emit(GuardProfileLoaded(data));
      case FailureResult(:final failure):
        emit(GuardProfileFailure(failure.message));
    }
  }
}
