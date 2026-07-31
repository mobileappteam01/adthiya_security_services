import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:adithya_security_services/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:injectable/injectable.dart';

/// Authenticates an agent with mobile and password.
@injectable
class LoginUseCase {
  LoginUseCase(this._authenticationRepository);

  final AuthenticationRepository _authenticationRepository;

  Future<Result<AuthenticatedUser>> execute({
    required String mobile,
    required String password,
  }) {
    return _authenticationRepository.login(
      mobile: mobile,
      password: password,
    );
  }
}
