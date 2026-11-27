/// Navigation contract for selecting a company from Home / Company List.
///
/// Phase 3 destination: [companyGuardsPath] → company-scoped Guards page.
typedef OnCompanySelected = void Function(int companyId);

/// Path helpers for the company → guards flow.
abstract final class CompanyNavigationContract {
  /// Path template: `/companies/:companyId/guards`
  static const String companyGuardsPathTemplate = '/companies/:companyId/guards';

  /// Builds a concrete company-scoped guards path for [companyId].
  static String companyGuardsPath(int companyId) =>
      '/companies/$companyId/guards';
}
