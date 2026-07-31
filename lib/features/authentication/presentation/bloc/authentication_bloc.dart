import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/domain/usecases/login_use_case.dart';
import 'package:adithya_security_services/features/authentication/presentation/bloc/authentication_event.dart';
import 'package:adithya_security_services/features/authentication/presentation/bloc/authentication_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc(this._loginUseCase)
      : super(const AuthenticationInitial()) {
    on<AuthenticationLoginSubmitted>(_onLoginSubmitted);
  }

  final LoginUseCase _loginUseCase;

  Future<void> _onLoginSubmitted(
    AuthenticationLoginSubmitted event,
    Emitter<AuthenticationState> emit,
  ) async {
    final mobile = event.mobile.trim();
    final password = event.password;

    if (mobile.isEmpty) {
      emit(const AuthenticationFailure('Mobile number is required'));
      return;
    }
    if (password.isEmpty) {
      emit(const AuthenticationFailure('Password is required'));
      return;
    }

    emit(const AuthenticationLoading());

    final result = await _loginUseCase.execute(
      mobile: mobile,
      password: password,
    );

    switch (result) {
      case Success(:final data):
        emit(AuthenticationSuccess(data));
      case FailureResult(:final failure):
        emit(AuthenticationFailure(failure.message));
    }
  }
}
