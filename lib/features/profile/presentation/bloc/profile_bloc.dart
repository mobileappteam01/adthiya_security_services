import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/domain/usecases/get_current_user_use_case.dart';
import 'package:adithya_security_services/features/profile/presentation/bloc/profile_event.dart';
import 'package:adithya_security_services/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._getCurrentUserUseCase) : super(const ProfileInitial()) {
    on<ProfileStarted>(_onStarted);
  }

  final GetCurrentUserUseCase _getCurrentUserUseCase;

  Future<void> _onStarted(
    ProfileStarted event,
    Emitter<ProfileState> emit,
  ) async {
    final result = await _getCurrentUserUseCase.execute();
    switch (result) {
      case Success(:final data):
        emit(ProfileReady(data));
      case FailureResult(:final failure):
        emit(ProfileFailure(failure.message));
    }
  }
}
