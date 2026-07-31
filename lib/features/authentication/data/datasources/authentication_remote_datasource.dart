import 'package:adithya_security_services/features/authentication/data/models/login_request_model.dart';
import 'package:adithya_security_services/features/authentication/data/models/login_response_model.dart';

/// Remote authentication API port.
abstract interface class AuthenticationRemoteDataSource {
  /// Performs agent login and returns the parsed response model.
  Future<LoginResponseModel> login(LoginRequestModel request);

  /// Revokes the current access token on the server.
  Future<void> logout();
}
