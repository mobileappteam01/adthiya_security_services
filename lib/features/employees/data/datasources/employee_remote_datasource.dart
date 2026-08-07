import 'package:adithya_security_services/features/employees/data/models/employees_list_response_model.dart';

/// Remote contract for employee list APIs.
// ignore: one_member_abstracts -- intentional port for DIP / Injectable binding
abstract interface class EmployeeRemoteDataSource {
  /// `GET /employees` with optional pagination + search query params.
  Future<EmployeesListResponseModel> getEmployees({
    required int page,
    required int perPage,
    String? search,
  });
}
