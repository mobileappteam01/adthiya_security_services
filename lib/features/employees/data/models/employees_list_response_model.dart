import 'package:adithya_security_services/features/employees/data/models/employee_model.dart';
import 'package:adithya_security_services/features/employees/domain/entities/employees_page.dart';
import 'package:equatable/equatable.dart';

/// Transport DTO for `GET /employees` list responses.
///
/// Supports common envelope shapes:
/// - `{ "success": true, "data": [...], "meta": {...} }`
/// - `{ "employees": [...], "pagination": {...} }`
/// - bare `[...]`
final class EmployeesListResponseModel extends Equatable {
  const EmployeesListResponseModel({
    required this.employees,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory EmployeesListResponseModel.fromJson(
    Object? raw, {
    required int requestedPage,
    required int requestedPerPage,
    String? Function(String?)? resolvePhotoUrl,
  }) {
    if (raw is List) {
      final employees = _parseEmployees(raw, resolvePhotoUrl: resolvePhotoUrl);
      return EmployeesListResponseModel(
        employees: employees,
        currentPage: requestedPage,
        lastPage: requestedPage,
        perPage: requestedPerPage,
        total: employees.length,
      );
    }

    if (raw is! Map) {
      throw const FormatException('Invalid employees list response');
    }

    final json = Map<String, dynamic>.from(raw);
    final listRaw = json['data'] ??
        json['employees'] ??
        json['results'] ??
        json['items'];

    if (listRaw is! List) {
      throw const FormatException(
        'Employees list response missing data array',
      );
    }

    final employees =
        _parseEmployees(listRaw, resolvePhotoUrl: resolvePhotoUrl);
    final meta = _asMap(json['meta'] ?? json['pagination'] ?? json['page']);

    final currentPage = _readInt(
          meta?['current_page'] ?? meta?['page'] ?? json['current_page'],
        ) ??
        requestedPage;
    final perPage = _readInt(
          meta?['per_page'] ?? meta?['page_size'] ?? json['per_page'],
        ) ??
        requestedPerPage;
    final total = _readInt(
          meta?['total'] ?? json['total'],
        ) ??
        employees.length;
    final lastPage = _readInt(
          meta?['last_page'] ??
              meta?['total_pages'] ??
              json['last_page'] ??
              json['total_pages'],
        ) ??
        _deriveLastPage(total: total, perPage: perPage, currentPage: currentPage);

    return EmployeesListResponseModel(
      employees: employees,
      currentPage: currentPage,
      lastPage: lastPage < 1 ? 1 : lastPage,
      perPage: perPage < 1 ? requestedPerPage : perPage,
      total: total < 0 ? employees.length : total,
    );
  }

  final List<EmployeeModel> employees;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  EmployeesPage toEntity() {
    return EmployeesPage(
      employees: employees.map((model) => model.toEntity()).toList(),
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
    );
  }

  static List<EmployeeModel> _parseEmployees(
    List<dynamic> raw, {
    String? Function(String?)? resolvePhotoUrl,
  }) {
    return raw.map((item) {
      if (item is! Map) {
        throw FormatException('Invalid employee item: $item');
      }
      return EmployeeModel.fromJson(
        Map<String, dynamic>.from(item),
        resolvePhotoUrl: resolvePhotoUrl,
      );
    }).toList();
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  static int? _readInt(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }

  static int _deriveLastPage({
    required int total,
    required int perPage,
    required int currentPage,
  }) {
    if (perPage <= 0) {
      return currentPage;
    }
    final pages = (total / perPage).ceil();
    return pages < 1 ? 1 : pages;
  }

  @override
  List<Object?> get props => [
        employees,
        currentPage,
        lastPage,
        perPage,
        total,
      ];
}
