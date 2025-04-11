import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:stream_transform/stream_transform.dart';

import 'customer_invoice_event.dart';
import 'customer_invoice_state.dart';

final class LogisticCustomerInvoiceBloc extends BaseBloc<LogisticCustomerInvoiceEvent, LogisticCustomerInvoiceState> {
  LogisticCustomerInvoiceBloc({required this.logisticRepository, required this.loadingHandler})
    : super(const LogisticCustomerInvoiceState()) {
    on<LogisticCustomerInvoiceFetch>(_onFetch, transformer: restartable());
    on<LogisticCustomerInvoiceFetchFilter>(_onFetchFilter, transformer: restartable());
    on<LogisticsCustomerInvoiceNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsCustomerInvoicePreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsCustomerInvoicePageChanged>(_onPageChanged, transformer: restartable());
    on<LogisticCustomerInvoiceRefresh>(_onRefresh, transformer: restartable());
    on<LogisticCustomerInvoiceSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<LogisticCustomerInvoiceDeleted>(_onDeleted, transformer: restartable());
    on<LogisticCustomerInvoiceFilterChanged>(_onFilterChanged, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(LogisticCustomerInvoiceFetch event, Emitter<LogisticCustomerInvoiceState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getCustomerInvoice(
        page: state.currentPage,
        searchQuery: state.searchQuery,
        types: state.filter.types.toList(growable: false),
      ),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onFetchFilter(
    LogisticCustomerInvoiceFetchFilter event,
    Emitter<LogisticCustomerInvoiceState> emit,
  ) async {
    final result = await processRequest(
      logisticRepository.getCustomerInvoiceFilterData,
      loadingHandler: (loading) => emit(state.copyWith(filterData: state.filterData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(filterData: state.filterData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(filterData: DataState(data: result)));
    }
  }

  Future<void> _onNextPage(LogisticsCustomerInvoiceNextPage event, Emitter<LogisticCustomerInvoiceState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticCustomerInvoiceRefresh());
    }
  }

  Future<void> _onPreviousPage(
    LogisticsCustomerInvoicePreviousPage event,
    Emitter<LogisticCustomerInvoiceState> emit,
  ) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticCustomerInvoiceRefresh());
    }
  }

  Future<void> _onPageChanged(
    LogisticsCustomerInvoicePageChanged event,
    Emitter<LogisticCustomerInvoiceState> emit,
  ) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticCustomerInvoiceRefresh());
  }

  FutureOr<void> _onRefresh(LogisticCustomerInvoiceRefresh event, Emitter<LogisticCustomerInvoiceState> emit) {
    emit(state.copyWith(data: []));
    add(const LogisticCustomerInvoiceFetch());
  }

  void _onSearchQueryChanged(
    LogisticCustomerInvoiceSearchQueryChanged event,
    Emitter<LogisticCustomerInvoiceState> emit,
  ) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const LogisticCustomerInvoiceRefresh());
      return;
    }
    add(const LogisticCustomerInvoiceFetch());
  }

  Future<void> _onDeleted(LogisticCustomerInvoiceDeleted event, Emitter<LogisticCustomerInvoiceState> emit) async {
    await processRequest(
      () => logisticRepository.deleteCustomerInvoice(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const LogisticCustomerInvoiceRefresh());
  }

  Future<void> _onFilterChanged(
    LogisticCustomerInvoiceFilterChanged event,
    Emitter<LogisticCustomerInvoiceState> emit,
  ) async {
    if (state.filter == event.filter) return;

    emit(state.copyWith(filter: event.filter, currentPage: 1, data: []));
    add(const LogisticCustomerInvoiceFetch());
  }
}
