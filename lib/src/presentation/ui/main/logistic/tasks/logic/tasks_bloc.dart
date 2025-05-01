import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'tasks_event.dart';

typedef LogisticTasksState = PaginationState<LogisticVehicleTaskData>;

final class LogisticTasksBloc extends BaseBloc<LogisticTasksEvent, LogisticTasksState> {
  LogisticTasksBloc({required this.logisticRepository}) : super(const LogisticTasksState()) {
    on<LogisticTasksFetch>(_onFetch, transformer: restartable());
    on<LogisticsTasksNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsTasksPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsTasksPageChanged>(_onPageChanged, transformer: restartable());
    on<LogisticTasksRefresh>(_onRefresh, transformer: restartable());
    on<LogisticTasksSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
  }

  @protected
  final LogisticRepository logisticRepository;

  Future<void> _onFetch(LogisticTasksFetch event, Emitter<LogisticTasksState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getVehicleTasks(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(LogisticsTasksNextPage event, Emitter<LogisticTasksState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticTasksRefresh());
    }
  }

  Future<void> _onPreviousPage(LogisticsTasksPreviousPage event, Emitter<LogisticTasksState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticTasksRefresh());
    }
  }

  Future<void> _onPageChanged(LogisticsTasksPageChanged event, Emitter<LogisticTasksState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticTasksRefresh());
  }

  FutureOr<void> _onRefresh(LogisticTasksRefresh event, Emitter<LogisticTasksState> emit) {
    emit(state.copyWith(data: []));
    add(const LogisticTasksFetch());
  }

  void _onSearchQueryChanged(LogisticTasksSearchQueryChanged event, Emitter<LogisticTasksState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const LogisticTasksRefresh());
      return;
    }
    add(const LogisticTasksFetch());
  }
}
