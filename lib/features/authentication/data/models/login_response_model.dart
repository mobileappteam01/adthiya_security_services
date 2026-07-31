import 'package:adithya_security_services/features/authentication/data/models/authenticated_user_model.dart';
import 'package:equatable/equatable.dart';

/// Login response DTO for `POST /api/v1/agent/login`.
final class LoginResponseModel extends Equatable {
  const LoginResponseModel({
    required this.success,
    required this.token,
    required this.agent,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final agentJson = json['agent'];
    if (agentJson is! Map) {
      throw const FormatException('Login response missing agent object');
    }

    return LoginResponseModel(
      success: json['success'] as bool? ?? false,
      token: json['token'] as String,
      agent: AuthenticatedUserModel.fromJson(
        Map<String, dynamic>.from(agentJson),
      ),
    );
  }

  final bool success;
  final String token;
  final AuthenticatedUserModel agent;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'success': success,
      'token': token,
      'agent': agent.toJson(),
    };
  }

  @override
  List<Object?> get props => [success, token, agent];
}
