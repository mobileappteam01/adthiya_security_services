import 'package:adithya_security_services/features/authentication/domain/entities/authenticated_user.dart';
import 'package:equatable/equatable.dart';

/// Transport representation of an authenticated agent.
final class AuthenticatedUserModel extends Equatable {
  const AuthenticatedUserModel({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
  });

  factory AuthenticatedUserModel.fromJson(Map<String, dynamic> json) {
    return AuthenticatedUserModel(
      id: _readInt(json['id']),
      name: _readString(json['name'], field: 'name'),
      mobile: _readString(json['mobile'], field: 'mobile'),
      email: _readOptionalString(json['email']) ?? '',
    );
  }

  factory AuthenticatedUserModel.fromEntity(AuthenticatedUser user) {
    return AuthenticatedUserModel(
      id: user.id,
      name: user.name,
      mobile: user.mobile,
      email: user.email,
    );
  }

  final int id;
  final String name;
  final String mobile;
  final String email;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'mobile': mobile,
      'email': email,
    };
  }

  AuthenticatedUser toEntity() {
    return AuthenticatedUser(
      id: id,
      name: name,
      mobile: mobile,
      email: email,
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

  static String _readString(Object? value, {required String field}) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    throw FormatException('Expected non-empty String for $field, got: $value');
  }

  static String? _readOptionalString(Object? value) {
    if (value == null) {
      return null;
    }
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  @override
  List<Object?> get props => [id, name, mobile, email];
}
