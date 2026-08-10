import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/app_update/domain/usecases/evaluate_app_update_use_case.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_event.dart';
import 'package:adithya_security_services/features/app_update/presentation/bloc/app_update_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  AppUpdateBloc(this._evaluateAppUpdateUseCase)
      : super(const AppUpdateInitial()) {
    on<AppUpdateCheckRequested>(_onCheckRequested);
  }

  final EvaluateAppUpdateUseCase _evaluateAppUpdateUseCase;

  Future<void> _onCheckRequested(
    AppUpdateCheckRequested event,
    Emitter<AppUpdateState> emit,
  ) async {
    emit(const AppUpdateChecking());
    final result = await _evaluateAppUpdateUseCase.execute();
    switch (result) {
      case Success(:final data):
        if (data == null) {
          emit(const AppUpdateUpToDate());
        } else {
          emit(AppUpdateAvailable(data));
        }
      case FailureResult():
        emit(const AppUpdateCheckFailed());
    }
  }
}
