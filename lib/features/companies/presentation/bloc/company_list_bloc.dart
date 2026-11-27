import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/companies/domain/usecases/get_company_directory_use_case.dart';
import 'package:adithya_security_services/features/companies/presentation/bloc/company_list_bloc_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'package:adithya_security_services/features/companies/presentation/bloc/company_list_bloc_models.dart';

class CompanyListBloc extends Bloc<CompanyListEvent, CompanyListState> {
  CompanyListBloc(this._getCompanyDirectoryUseCase)
      : super(const CompanyListInitial()) {
    on<CompanyListRequested>(_onRequested);
    on<CompanyListRefreshed>(_onRefreshed);
  }

  final GetCompanyDirectoryUseCase _getCompanyDirectoryUseCase;

  Future<void> _onRequested(
    CompanyListRequested event,
    Emitter<CompanyListState> emit,
  ) async {
    emit(const CompanyListLoading());
    await _load(emit);
  }

  Future<void> _onRefreshed(
    CompanyListRefreshed event,
    Emitter<CompanyListState> emit,
  ) async {
    final current = state;
    if (current is CompanyListLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const CompanyListLoading());
    }
    await _load(emit);
  }

  Future<void> _load(Emitter<CompanyListState> emit) async {
    final result = await _getCompanyDirectoryUseCase.execute();
    switch (result) {
      case Success(:final data):
        if (data.isEmpty) {
          emit(const CompanyListEmpty());
        } else {
          emit(CompanyListLoaded(data));
        }
      case FailureResult(:final failure):
        emit(CompanyListFailure(failure.message));
    }
  }
}
