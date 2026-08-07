import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guards_page_result.dart';
import 'package:adithya_security_services/features/guards/domain/repositories/guards_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetGuardsUseCase {
  GetGuardsUseCase(this._repository);

  final GuardsRepository _repository;

  static const int defaultPerPage = 15;

  Future<Result<GuardsPageResult>> execute({
    int page = 1,
    int perPage = defaultPerPage,
    String? search,
  }) {
    final normalizedPage = page < 1 ? 1 : page;
    final normalizedPerPage = perPage < 1 ? defaultPerPage : perPage;
    final query = search?.trim();

    return _repository.getEmployees(
      page: normalizedPage,
      perPage: normalizedPerPage,
      search: (query == null || query.isEmpty) ? null : query,
    );
  }
}
