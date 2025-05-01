import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:stream_transform/stream_transform.dart';

import 'customer_invoice_event.dart';
import 'customer_invoice_state.dart';

final class FinanceCustomerInvoiceBloc extends BaseBloc<FinanceCustomerInvoiceEvent, FinanceCustomerInvoiceState> {
  FinanceCustomerInvoiceBloc({required this.financeRepository, required this.loadingHandler})
    : super(const FinanceCustomerInvoiceState()) {
    on<FinanceCustomerInvoiceFetch>(_onFetch, transformer: restartable());
    on<FinanceCustomerInvoiceFetchFilter>(_onFetchFilter, transformer: restartable());
    on<FinancesCustomerInvoiceNextPage>(_onNextPage, transformer: restartable());
    on<FinancesCustomerInvoicePreviousPage>(_onPreviousPage, transformer: restartable());
    on<FinancesCustomerInvoicePageChanged>(_onPageChanged, transformer: restartable());
    on<FinanceCustomerInvoiceRefresh>(_onRefresh, transformer: restartable());
    on<FinanceCustomerInvoiceDelete>(_onDelete, transformer: restartable());
    on<FinanceCustomerInvoiceSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<FinanceCustomerInvoiceFilterChanged>(_onFilterChanged, transformer: restartable());
  }

  @protected
  final FinanceRepository financeRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(FinanceCustomerInvoiceFetch event, Emitter<FinanceCustomerInvoiceState> emit) async {
    final result = await processRequest(
      () => financeRepository.getCustomerInvoiceList(
        page: state.currentPage,
        searchQuery: state.searchQuery,
        startDate: state.filter.startDate,
        endDate: state.filter.endDate,
        status: state.filter.status,
        customers: state.filter.customers.map((e) => e.id).toList(),
      ),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onFetchFilter(
    FinanceCustomerInvoiceFetchFilter event,
    Emitter<FinanceCustomerInvoiceState> emit,
  ) async {
    final result = await processRequest(
      financeRepository.getCustomerInvoiceFilter,
      loadingHandler: (loading) => emit(state.copyWith(filterData: state.filterData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(filterData: state.filterData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(filterData: DataState(data: result)));
    }
  }

  Future<void> _onNextPage(FinancesCustomerInvoiceNextPage event, Emitter<FinanceCustomerInvoiceState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const FinanceCustomerInvoiceRefresh());
    }
  }

  Future<void> _onPreviousPage(
    FinancesCustomerInvoicePreviousPage event,
    Emitter<FinanceCustomerInvoiceState> emit,
  ) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const FinanceCustomerInvoiceRefresh());
    }
  }

  Future<void> _onPageChanged(
    FinancesCustomerInvoicePageChanged event,
    Emitter<FinanceCustomerInvoiceState> emit,
  ) async {
    emit(state.copyWith(currentPage: event.page));
    add(const FinanceCustomerInvoiceRefresh());
  }

  FutureOr<void> _onRefresh(FinanceCustomerInvoiceRefresh event, Emitter<FinanceCustomerInvoiceState> emit) {
    emit(state.copyWith(data: []));
    add(const FinanceCustomerInvoiceFetch());
  }

  void _onSearchQueryChanged(
    FinanceCustomerInvoiceSearchQueryChanged event,
    Emitter<FinanceCustomerInvoiceState> emit,
  ) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const FinanceCustomerInvoiceRefresh());
      return;
    }
    add(const FinanceCustomerInvoiceFetch());
  }

  Future<void> _onDelete(FinanceCustomerInvoiceDelete event, Emitter<FinanceCustomerInvoiceState> emit) async {
    await processRequest(
      () => financeRepository.deleteFinanceCustomerInvoice(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const FinanceCustomerInvoiceRefresh());
  }

  Future<void> _onFilterChanged(
    FinanceCustomerInvoiceFilterChanged event,
    Emitter<FinanceCustomerInvoiceState> emit,
  ) async {
    if (state.filter == event.filter) return;

    emit(state.copyWith(filter: event.filter, currentPage: 1, data: []));
    add(const FinanceCustomerInvoiceFetch());
  }
}
