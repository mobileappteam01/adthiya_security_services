import 'package:adithya_security_services/core/error/result/result.dart';
import 'package:adithya_security_services/features/guards/domain/entities/guard_employee.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/get_guards_use_case.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/save_guard_overtime_use_case.dart';
import 'package:adithya_security_services/features/guards/domain/usecases/set_guard_attendance_use_case.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_event.dart';
import 'package:adithya_security_services/features/guards/presentation/bloc/guards_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class GuardsBloc extends Bloc<GuardsEvent, GuardsState> {
  GuardsBloc(
    this._getGuardsUseCase,
    this._setGuardAttendanceUseCase,
    this._saveGuardOvertimeUseCase,
  ) : super(const GuardsInitial()) {
    on<GuardsListRequested>(_onListRequested);
    on<GuardsListRefreshed>(_onListRefreshed);
    on<GuardsSearchChanged>(_onSearchChanged);
    on<GuardsListLoadMoreRequested>(_onLoadMoreRequested);
    on<GuardsAttendanceMarked>(_onAttendanceMarked);
    on<GuardsOvertimeSubmitted>(_onOvertimeSubmitted);
    on<GuardsCardMessageCleared>(_onCardMessageCleared);
  }

  final GetGuardsUseCase _getGuardsUseCase;
  final SetGuardAttendanceUseCase _setGuardAttendanceUseCase;
  final SaveGuardOvertimeUseCase _saveGuardOvertimeUseCase;

  String _searchQuery = '';
  bool _isFetchInFlight = false;

  Future<void> _onListRequested(
    GuardsListRequested event,
    Emitter<GuardsState> emit,
  ) async {
    _searchQuery = event.search?.trim() ?? '';
    emit(const GuardsLoading());
    await _fetchPage(page: 1, emit: emit, append: false);
  }

  Future<void> _onListRefreshed(
    GuardsListRefreshed event,
    Emitter<GuardsState> emit,
  ) async {
    if (event.search != null) {
      _searchQuery = event.search!.trim();
    }

    final current = state;
    if (current is GuardsLoaded) {
      emit(current.copyWith(isRefreshing: true, isLoadingMore: false));
    } else {
      emit(const GuardsLoading());
    }

    await _fetchPage(page: 1, emit: emit, append: false);
  }

  Future<void> _onSearchChanged(
    GuardsSearchChanged event,
    Emitter<GuardsState> emit,
  ) async {
    _searchQuery = event.search.trim();
    emit(const GuardsLoading());
    await _fetchPage(page: 1, emit: emit, append: false);
  }

  Future<void> _onLoadMoreRequested(
    GuardsListLoadMoreRequested event,
    Emitter<GuardsState> emit,
  ) async {
    final current = state;
    if (current is! GuardsLoaded ||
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

  Future<void> _onAttendanceMarked(
    GuardsAttendanceMarked event,
    Emitter<GuardsState> emit,
  ) async {
    final current = state;
    if (current is! GuardsLoaded) {
      return;
    }
    if (current.attendanceLoadingIds.contains(event.employeeId)) {
      return;
    }

    final index =
        current.employees.indexWhere((e) => e.id == event.employeeId);
    if (index < 0) {
      return;
    }

    final employee = current.employees[index];

    if (employee.isTodayAttendanceLocked) {
      emit(
        current.copyWith(
          cardErrors: {
            ...current.cardErrors,
            event.employeeId:
                'Attendance has already been marked for today.',
          },
        ),
      );
      return;
    }

    if (event.status == GuardAttendanceStatus.present &&
        event.shift == null) {
      emit(
        current.copyWith(
          cardErrors: {
            ...current.cardErrors,
            event.employeeId: 'Select a shift to mark Present.',
          },
        ),
      );
      return;
    }

    final loadingIds = {...current.attendanceLoadingIds, event.employeeId};
    final errors = Map<int, String>.from(current.cardErrors)
      ..remove(event.employeeId);
    emit(
      current.copyWith(
        attendanceLoadingIds: loadingIds,
        cardErrors: errors,
      ),
    );

    final result = await _setGuardAttendanceUseCase.execute(
      employee: employee,
      status: event.status,
      shift: event.shift,
    );

    final latest = state;
    if (latest is! GuardsLoaded) {
      return;
    }

    final clearedLoading = {...latest.attendanceLoadingIds}
      ..remove(event.employeeId);

    switch (result) {
      case Success(:final data):
        final updated = [...latest.employees];
        final replaceIndex =
            updated.indexWhere((e) => e.id == event.employeeId);
        if (replaceIndex >= 0) {
          updated[replaceIndex] = data;
        }
        emit(
          latest.copyWith(
            employees: updated,
            attendanceLoadingIds: clearedLoading,
          ),
        );
      case FailureResult(:final failure):
        emit(
          latest.copyWith(
            attendanceLoadingIds: clearedLoading,
            cardErrors: {
              ...latest.cardErrors,
              event.employeeId: failure.message,
            },
          ),
        );
    }
  }

  Future<void> _onOvertimeSubmitted(
    GuardsOvertimeSubmitted event,
    Emitter<GuardsState> emit,
  ) async {
    final current = state;
    if (current is! GuardsLoaded) {
      return;
    }
    if (current.overtimeLoadingIds.contains(event.employeeId)) {
      return;
    }

    final index =
        current.employees.indexWhere((e) => e.id == event.employeeId);
    if (index < 0) {
      return;
    }

    final employee = current.employees[index];
    final hours = event.hours;

    final loadingIds = {...current.overtimeLoadingIds, event.employeeId};
    final errors = Map<int, String>.from(current.cardErrors)
      ..remove(event.employeeId);
    emit(
      current.copyWith(
        overtimeLoadingIds: loadingIds,
        cardErrors: errors,
      ),
    );

    final result = await _saveGuardOvertimeUseCase.execute(
      employee: employee,
      hours: hours,
    );

    final latest = state;
    if (latest is! GuardsLoaded) {
      return;
    }

    final clearedLoading = {...latest.overtimeLoadingIds}
      ..remove(event.employeeId);

    switch (result) {
      case Success(:final data):
        final updated = [...latest.employees];
        final replaceIndex =
            updated.indexWhere((e) => e.id == event.employeeId);
        if (replaceIndex >= 0) {
          updated[replaceIndex] = data;
        }
        emit(
          latest.copyWith(
            employees: updated,
            overtimeLoadingIds: clearedLoading,
          ),
        );
      case FailureResult(:final failure):
        // Preserve existing overtime values; surface card-level error.
        emit(
          latest.copyWith(
            overtimeLoadingIds: clearedLoading,
            cardErrors: {
              ...latest.cardErrors,
              event.employeeId: failure.message,
            },
          ),
        );
    }
  }

  void _onCardMessageCleared(
    GuardsCardMessageCleared event,
    Emitter<GuardsState> emit,
  ) {
    final current = state;
    if (current is! GuardsLoaded) {
      return;
    }
    if (!current.cardErrors.containsKey(event.employeeId)) {
      return;
    }
    final errors = Map<int, String>.from(current.cardErrors)
      ..remove(event.employeeId);
    emit(current.copyWith(cardErrors: errors));
  }

  Future<void> _fetchPage({
    required int page,
    required Emitter<GuardsState> emit,
    required bool append,
    List<GuardEmployee> previous = const [],
  }) async {
    if (_isFetchInFlight && append) {
      return;
    }
    _isFetchInFlight = true;

    final result = await _getGuardsUseCase.execute(
      page: page,
      search: _searchQuery.isEmpty ? null : _searchQuery,
    );

    _isFetchInFlight = false;

    switch (result) {
      case Success(:final data):
        final employees = append
            ? <GuardEmployee>[...previous, ...data.employees]
            : data.employees;

        if (employees.isEmpty) {
          emit(GuardsEmpty(searchQuery: _searchQuery));
          return;
        }

        emit(
          GuardsLoaded(
            employees: employees,
            currentPage: data.currentPage,
            hasMore: data.hasMore,
            searchQuery: _searchQuery,
          ),
        );
      case FailureResult(:final failure):
        final current = state;
        if (current is GuardsLoaded && (append || current.isRefreshing)) {
          emit(current.copyWith(isLoadingMore: false, isRefreshing: false));
          return;
        }
        emit(
          GuardsFailure(
            failure.message,
            searchQuery: _searchQuery,
          ),
        );
    }
  }
}
