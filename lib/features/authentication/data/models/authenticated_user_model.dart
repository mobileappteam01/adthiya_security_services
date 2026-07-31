import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:equatable/equatable.dart';

/// Transport representation of an authenticated agent.
final class AuthenticatedUserModel extends Equatable {
  const AuthenticatedUserModel({
    required this.id,
    required this.name,
    required this.mobile,
  });

  factory AuthenticatedUserModel.fromJson(Map<String, dynamic> json) {
    return AuthenticatedUserModel(
      id: _readInt(json['id']),
      name: json['name'] as String,
      mobile: json['mobile'] as String,
    );
  }

  final int id;
  final String name;
  final String mobile;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'mobile': mobile,
    };
  }

  AuthenticatedUser toEntity() {
    return AuthenticatedUser(
      id: id,
      name: name,
      mobile: mobile,
    );
  }

  static int _readInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.parse(value);
    }
    throw FormatException('Expected int for agent id, got: $value');
  }

  @override
  List<Object?> get props => [id, name, mobile];
}
