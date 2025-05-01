import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'delivery_statuses_event.dart';

typedef LogisticDeliveryStatusState = PaginationState<LogisticDeliveryStatusData>;

final class LogisticDeliveryStatusBloc extends BaseBloc<LogisticDeliveryStatusEvent, LogisticDeliveryStatusState> {
  LogisticDeliveryStatusBloc({required this.logisticRepository, required this.loadingHandler})
    : super(const LogisticDeliveryStatusState()) {
    on<LogisticDeliveryStatusFetch>(_onFetch, transformer: restartable());
    on<LogisticsDeliveryStatusNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsDeliveryStatusPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsDeliveryStatusPageChanged>(_onPageChanged, transformer: restartable());
    on<LogisticDeliveryStatusRefresh>(_onRefresh, transformer: restartable());
    on<LogisticDeliveryStatusSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<LogisticDeliveryStatusDeleted>(_onDeleted, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(LogisticDeliveryStatusFetch event, Emitter<LogisticDeliveryStatusState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getDeliveryStatuses(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(LogisticsDeliveryStatusNextPage event, Emitter<LogisticDeliveryStatusState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticDeliveryStatusRefresh());
    }
  }

  Future<void> _onPreviousPage(
    LogisticsDeliveryStatusPreviousPage event,
    Emitter<LogisticDeliveryStatusState> emit,
  ) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticDeliveryStatusRefresh());
    }
  }

  Future<void> _onPageChanged(
    LogisticsDeliveryStatusPageChanged event,
    Emitter<LogisticDeliveryStatusState> emit,
  ) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticDeliveryStatusRefresh());
  }

  FutureOr<void> _onRefresh(LogisticDeliveryStatusRefresh event, Emitter<LogisticDeliveryStatusState> emit) {
    emit(state.copyWith(data: []));
    add(const LogisticDeliveryStatusFetch());
  }

  void _onSearchQueryChanged(
    LogisticDeliveryStatusSearchQueryChanged event,
    Emitter<LogisticDeliveryStatusState> emit,
  ) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const LogisticDeliveryStatusRefresh());
      return;
    }
    add(const LogisticDeliveryStatusFetch());
  }

  Future<void> _onDeleted(LogisticDeliveryStatusDeleted event, Emitter<LogisticDeliveryStatusState> emit) async {
    await processRequest(
      () => logisticRepository.deleteDeliveryStatus(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const LogisticDeliveryStatusRefresh());
  }
}
