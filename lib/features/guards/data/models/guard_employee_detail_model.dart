import 'package:adithya_security_services/features/guards/data/models/attendance_model.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee_detail.dart';
import 'package:equatable/equatable.dart';

final class GuardEmployeeDetailModel extends Equatable {
  const GuardEmployeeDetailModel({
    required this.id,
    required this.name,
    required this.mobile,
    required this.companyId,
    required this.companyName,
    required this.dailySalary,
    required this.attendance,
    this.photoUrl,
    this.address,
  });

  factory GuardEmployeeDetailModel.fromJson(
    Map<String, dynamic> json, {
    required String? Function(String?) resolvePhotoUrl,
  }) {
    final data = json['data'];
    final root = data is Map ? Map<String, dynamic>.from(data) : json;

    final attendanceRaw = root['attendance'];
    final attendance = <AttendanceModel>[];
    if (attendanceRaw is List) {
      for (final item in attendanceRaw) {
        if (item is Map) {
          attendance.add(
            AttendanceModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return GuardEmployeeDetailModel(
      id: _readInt(root['id']),
      name: (root['name'] ?? '').toString(),
      mobile: (root['mobile'] ?? '').toString(),
      companyId: _readInt(root['company_id']),
      companyName: (root['company_name'] ?? '').toString(),
      dailySalary: _readDouble(root['daily_salary']),
      photoUrl: resolvePhotoUrl(_optionalString(root['photo_url'])),
      address: _optionalString(root['address']),
      attendance: attendance,
    );
  }

  final int id;
  final String name;
  final String mobile;
  final int companyId;
  final String companyName;
  final double dailySalary;
  final String? photoUrl;
  final String? address;
  final List<AttendanceModel> attendance;

  GuardEmployeeDetail toEntity() {
    return GuardEmployeeDetail(
      id: id,
      name: name,
      mobile: mobile,
      companyId: companyId,
      companyName: companyName,
      dailySalary: dailySalary,
      photoUrl: photoUrl,
      address: address,
      attendance: attendance.map((item) => item.toEntity()).toList(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        mobile,
        companyId,
        companyName,
        dailySalary,
        photoUrl,
        address,
        attendance,
      ];
}

int _readInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

double _readDouble(Object? value) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0;
  }
  return 0;
}

String? _optionalString(Object? value) {
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
