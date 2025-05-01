import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:stream_transform/stream_transform.dart';

import 'my_invoice_event.dart';
import 'my_invoice_state.dart';

final class FinanceInvoiceBloc extends BaseBloc<FinanceInvoiceEvent, FinanceInvoiceState> {
  FinanceInvoiceBloc({required this.financeRepository}) : super(const FinanceInvoiceState()) {
    on<FinanceInvoiceFetch>(_onFetch, transformer: restartable());
    on<FinancesInvoiceNextPage>(_onNextPage, transformer: restartable());
    on<FinancesInvoicePreviousPage>(_onPreviousPage, transformer: restartable());
    on<FinancesInvoicePageChanged>(_onPageChanged, transformer: restartable());
    on<FinanceInvoiceRefresh>(_onRefresh, transformer: restartable());
    on<FinanceInvoiceSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<FinanceInvoiceFilterChanged>(_onFilterChanged, transformer: restartable());
  }

  @protected
  final FinanceRepository financeRepository;

  Future<void> _onFetch(FinanceInvoiceFetch event, Emitter<FinanceInvoiceState> emit) async {
    final result = await processRequest(
      () => financeRepository.getMyInvoiceList(
        page: state.currentPage,
        searchQuery: state.searchQuery,
        status: state.filter.status,
        endDate: state.filter.endDate,
        startDate: state.filter.startDate,
      ),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(FinancesInvoiceNextPage event, Emitter<FinanceInvoiceState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const FinanceInvoiceRefresh());
    }
  }

  Future<void> _onPreviousPage(FinancesInvoicePreviousPage event, Emitter<FinanceInvoiceState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const FinanceInvoiceRefresh());
    }
  }

  Future<void> _onPageChanged(FinancesInvoicePageChanged event, Emitter<FinanceInvoiceState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const FinanceInvoiceRefresh());
  }

  FutureOr<void> _onRefresh(FinanceInvoiceRefresh event, Emitter<FinanceInvoiceState> emit) {
    emit(state.copyWith(data: []));
    add(const FinanceInvoiceFetch());
  }

  void _onSearchQueryChanged(FinanceInvoiceSearchQueryChanged event, Emitter<FinanceInvoiceState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const FinanceInvoiceRefresh());
      return;
    }
    add(const FinanceInvoiceFetch());
  }

  void _onFilterChanged(FinanceInvoiceFilterChanged event, Emitter<FinanceInvoiceState> emit) {
    if (state.filter == event.filter) return;

    emit(state.copyWith(filter: event.filter, currentPage: 1, data: []));
    add(const FinanceInvoiceFetch());
  }
}
