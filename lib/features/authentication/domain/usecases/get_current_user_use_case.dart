import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:adithya_security_services/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:injectable/injectable.dart';

/// Loads the authenticated agent from memory or LocalStorage (no network).
@injectable
class GetCurrentUserUseCase {
  GetCurrentUserUseCase(this._authenticationRepository);

  final AuthenticationRepository _authenticationRepository;

  Future<Result<AuthenticatedUser?>> execute() {
    return _authenticationRepository.getCurrentUser();
  }
}
