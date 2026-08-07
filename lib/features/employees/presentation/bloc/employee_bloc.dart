import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/employees/domain/entities/employee.dart';
import 'package:adithya_security_services/features/employees/domain/usecases/get_employees_use_case.dart';
import 'package:adithya_security_services/features/employees/presentation/bloc/employee_event.dart';
import 'package:adithya_security_services/features/employees/presentation/bloc/employee_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  EmployeeBloc(this._getEmployeesUseCase) : super(const EmployeeInitial()) {
    on<EmployeeListRequested>(_onListRequested);
    on<EmployeeListRefreshed>(_onListRefreshed);
    on<EmployeeSearchChanged>(_onSearchChanged);
    on<EmployeeListLoadMoreRequested>(_onLoadMoreRequested);
  }

  final GetEmployeesUseCase _getEmployeesUseCase;

  String _searchQuery = '';
  bool _isFetchInFlight = false;

  Future<void> _onListRequested(
    EmployeeListRequested event,
    Emitter<EmployeeState> emit,
  ) async {
    _searchQuery = event.search?.trim() ?? '';
    emit(const EmployeeLoading());
    await _fetchPage(page: 1, emit: emit, append: false);
  }

  Future<void> _onListRefreshed(
    EmployeeListRefreshed event,
    Emitter<EmployeeState> emit,
  ) async {
    if (event.search != null) {
      _searchQuery = event.search!.trim();
    }

    final current = state;
    if (current is EmployeeLoaded) {
      emit(current.copyWith(isRefreshing: true, isLoadingMore: false));
    } else {
      emit(const EmployeeLoading());
    }

    await _fetchPage(page: 1, emit: emit, append: false);
  }

  Future<void> _onSearchChanged(
    EmployeeSearchChanged event,
    Emitter<EmployeeState> emit,
  ) async {
    _searchQuery = event.search.trim();
    emit(const EmployeeLoading());
    await _fetchPage(page: 1, emit: emit, append: false);
  }

  Future<void> _onLoadMoreRequested(
    EmployeeListLoadMoreRequested event,
    Emitter<EmployeeState> emit,
  ) async {
    final current = state;
    if (current is! EmployeeLoaded ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.isRefreshing ||
        _isFetchInFlight) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    await _fetchPage(
      page: current.currentPage + 1,
      emit: emit,
      append: true,
      previous: current.employees,
    );
  }

  Future<void> _fetchPage({
    required int page,
    required Emitter<EmployeeState> emit,
    required bool append,
    List<Employee> previous = const [],
  }) async {
    if (_isFetchInFlight && append) {
      return;
    }
    _isFetchInFlight = true;

    final result = await _getEmployeesUseCase.execute(
      page: page,
      search: _searchQuery.isEmpty ? null : _searchQuery,
    );

    _isFetchInFlight = false;

    switch (result) {
      case Success(:final data):
        final employees = append
            ? <Employee>[...previous, ...data.employees]
            : data.employees;

        if (employees.isEmpty) {
          emit(EmployeeEmpty(searchQuery: _searchQuery));
          return;
        }

        emit(
          EmployeeLoaded(
            employees: employees,
            currentPage: data.currentPage,
            hasMore: data.hasMore,
            searchQuery: _searchQuery,
          ),
        );
      case FailureResult(:final failure):
        final current = state;
        if (current is EmployeeLoaded && (append || current.isRefreshing)) {
          emit(current.copyWith(isLoadingMore: false, isRefreshing: false));
          return;
        }
        emit(
          EmployeeFailure(
            failure.message,
            searchQuery: _searchQuery,
          ),
        );
    }
  }
}
