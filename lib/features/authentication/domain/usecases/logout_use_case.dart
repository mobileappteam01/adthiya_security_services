import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class LogoutUseCase {
  LogoutUseCase(this._authenticationRepository);

  final AuthenticationRepository _authenticationRepository;

  Future<Result<void>> execute() => _authenticationRepository.logout();
}
