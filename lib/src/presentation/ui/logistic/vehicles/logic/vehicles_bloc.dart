import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:stream_transform/stream_transform.dart';

import 'vehicles_event.dart';
import 'vehicles_state.dart';

final class LogisticVehiclesBloc extends BaseBloc<LogisticVehiclesEvent, LogisticVehiclesState> {
  LogisticVehiclesBloc({required this.logisticRepository, required this.loadingHandler})
    : super(const LogisticVehiclesState()) {
    on<LogisticVehiclesFetch>(_onFetch, transformer: restartable());
    on<LogisticVehiclesNextPage>(_onNextPage, transformer: restartable());
    on<LogisticVehiclesPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticVehiclesPageChanged>(_onPageChanged, transformer: restartable());
    on<LogisticVehicleRefresh>(_onRefresh, transformer: restartable());
    on<LogisticVehicleSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<LogisticVehicleDeleted>(_onDeleted, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(LogisticVehiclesFetch event, Emitter<LogisticVehiclesState> emit) async {
    emit(state.copyWith(data: []));
    final result = await processRequest(
      () => logisticRepository.getVehicles(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(LogisticVehiclesNextPage event, Emitter<LogisticVehiclesState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticVehicleRefresh());
    }
  }

  Future<void> _onPreviousPage(LogisticVehiclesPreviousPage event, Emitter<LogisticVehiclesState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticVehicleRefresh());
    }
  }

  Future<void> _onPageChanged(LogisticVehiclesPageChanged event, Emitter<LogisticVehiclesState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticVehicleRefresh());
  }

  void _onSearchQueryChanged(LogisticVehicleSearchQueryChanged event, Emitter<LogisticVehiclesState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const LogisticVehicleRefresh());
      return;
    }
    add(const LogisticVehiclesFetch());
  }

  FutureOr<void> _onRefresh(LogisticVehicleRefresh event, Emitter<LogisticVehiclesState> emit) {
    emit(state.copyWith(data: []));
    add(const LogisticVehiclesFetch());
  }

  Future<void> _onDeleted(LogisticVehicleDeleted event, Emitter<LogisticVehiclesState> emit) async {
    /*await processRequest(
      () => logisticRepository.deleteUser(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const UsersRefresh());*/
    add(const LogisticVehicleRefresh());
  }
}
