import 'package:equatable/equatable.dart';

/// Assigned company visible to the authenticated agent.
///
/// Reusable across dashboard, employees, and future company list flows.
final class Company extends Equatable {
  const Company({
    required this.companyId,
    required this.companyName,
  });

  final int companyId;
  final String companyName;

  @override
  List<Object?> get props => [companyId, companyName];
}
