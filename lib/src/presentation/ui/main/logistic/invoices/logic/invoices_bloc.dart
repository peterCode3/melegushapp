import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'invoices_event.dart';

typedef LogisticInvoicesState = PaginationState<LogisticInvoiceData>;

final class LogisticInvoicesBloc extends BaseBloc<LogisticInvoicesEvent, LogisticInvoicesState> {
  LogisticInvoicesBloc({required this.logisticRepository, required this.loadingHandler})
    : super(const LogisticInvoicesState()) {
    on<LogisticInvoicesFetch>(_onFetch, transformer: restartable());
    on<LogisticsInvoicesNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsInvoicesPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsInvoicesPageChanged>(_onPageChanged, transformer: restartable());
    on<LogisticInvoicesRefresh>(_onRefresh, transformer: restartable());
    on<LogisticInvoicesSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<LogisticInvoicesDeleted>(_onDeleted, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(LogisticInvoicesFetch event, Emitter<LogisticInvoicesState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getInvoices(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(LogisticsInvoicesNextPage event, Emitter<LogisticInvoicesState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticInvoicesRefresh());
    }
  }

  Future<void> _onPreviousPage(LogisticsInvoicesPreviousPage event, Emitter<LogisticInvoicesState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticInvoicesRefresh());
    }
  }

  Future<void> _onPageChanged(LogisticsInvoicesPageChanged event, Emitter<LogisticInvoicesState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticInvoicesRefresh());
  }

  FutureOr<void> _onRefresh(LogisticInvoicesRefresh event, Emitter<LogisticInvoicesState> emit) {
    emit(state.copyWith(data: []));
    add(const LogisticInvoicesFetch());
  }

  void _onSearchQueryChanged(LogisticInvoicesSearchQueryChanged event, Emitter<LogisticInvoicesState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const LogisticInvoicesRefresh());
      return;
    }
    add(const LogisticInvoicesFetch());
  }

  Future<void> _onDeleted(LogisticInvoicesDeleted event, Emitter<LogisticInvoicesState> emit) async {
    await processRequest(
      () => logisticRepository.deleteInvoice(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const LogisticInvoicesRefresh());
  }
}
