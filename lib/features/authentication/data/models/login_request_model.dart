import 'package:equatable/equatable.dart';

/// Login request DTO for `POST /api/v1/agent/login`.
final class LoginRequestModel extends Equatable {
  const LoginRequestModel({
    required this.mobile,
    required this.password,
  });

  factory LoginRequestModel.fromJson(Map<String, dynamic> json) {
    return LoginRequestModel(
      mobile: json['mobile'] as String,
      password: json['password'] as String,
    );
  }

  final String mobile;
  final String password;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'mobile': mobile,
      'password': password,
    };
  }

  @override
  List<Object?> get props => [mobile, password];
}
