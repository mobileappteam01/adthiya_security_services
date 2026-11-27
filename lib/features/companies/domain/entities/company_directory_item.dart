import 'package:equatable/equatable.dart';

/// Aggregated company row for the Guards-tab Company List.
final class CompanyDirectoryItem extends Equatable {
  const CompanyDirectoryItem({
    required this.companyId,
    required this.companyName,
    required this.guardCount,
    required this.presentCount,
    required this.absentCount,
    required this.notMarkedCount,
  });

  final int companyId;
  final String companyName;
  final int guardCount;
  final int presentCount;
  final int absentCount;
  final int notMarkedCount;

  @override
  List<Object?> get props => [
        companyId,
        companyName,
        guardCount,
        presentCount,
        absentCount,
        notMarkedCount,
      ];
}
