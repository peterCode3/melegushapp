import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'destination_event.dart';

typedef LogisticDestinationState = PaginationState<LogisticDestinationData>;

final class LogisticDestinationBloc extends BaseBloc<LogisticDestinationEvent, LogisticDestinationState> {
  LogisticDestinationBloc({required this.logisticRepository, required this.loadingHandler})
    : super(const LogisticDestinationState()) {
    on<LogisticDestinationFetch>(_onFetch, transformer: restartable());
    on<LogisticsDestinationNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsDestinationPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsDestinationPageChanged>(_onPageChanged, transformer: restartable());
    on<LogisticDestinationRefresh>(_onRefresh, transformer: restartable());
    on<LogisticDestinationSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<LogisticDestinationDeleted>(_onDeleted, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(LogisticDestinationFetch event, Emitter<LogisticDestinationState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getDestinations(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(LogisticsDestinationNextPage event, Emitter<LogisticDestinationState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticDestinationRefresh());
    }
  }

  Future<void> _onPreviousPage(LogisticsDestinationPreviousPage event, Emitter<LogisticDestinationState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticDestinationRefresh());
    }
  }

  Future<void> _onPageChanged(LogisticsDestinationPageChanged event, Emitter<LogisticDestinationState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticDestinationRefresh());
  }

  FutureOr<void> _onRefresh(LogisticDestinationRefresh event, Emitter<LogisticDestinationState> emit) {
    emit(state.copyWith(data: []));
    add(const LogisticDestinationFetch());
  }

  void _onSearchQueryChanged(LogisticDestinationSearchQueryChanged event, Emitter<LogisticDestinationState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const LogisticDestinationRefresh());
      return;
    }
    add(const LogisticDestinationFetch());
  }

  Future<void> _onDeleted(LogisticDestinationDeleted event, Emitter<LogisticDestinationState> emit) async {
    await processRequest(
      () => logisticRepository.deleteDestination(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const LogisticDestinationRefresh());
  }
}
