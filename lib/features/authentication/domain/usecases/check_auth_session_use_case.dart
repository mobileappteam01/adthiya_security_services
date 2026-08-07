import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:injectable/injectable.dart';

/// Checks whether a persisted access token exists in SecureStorage.
@injectable
class CheckAuthSessionUseCase {
  CheckAuthSessionUseCase(this._authenticationRepository);

  final AuthenticationRepository _authenticationRepository;

  Future<Result<bool>> execute() {
    return _authenticationRepository.hasActiveSession();
  }
}
