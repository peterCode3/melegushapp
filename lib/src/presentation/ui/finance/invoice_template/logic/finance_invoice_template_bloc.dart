import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:stream_transform/stream_transform.dart';

import 'finance_invoice_template_event.dart';
import 'finance_invoice_template_state.dart';

final class FinanceInvoiceTemplateBloc extends BaseBloc<FinanceInvoiceTemplateEvent, FinanceInvoiceTemplateState> {
  FinanceInvoiceTemplateBloc({required this.financeRepository, required this.loadingHandler})
    : super(const FinanceInvoiceTemplateState()) {
    on<FinanceInvoiceTemplateFetch>(_onFetch, transformer: restartable());
    on<FinanceInvoiceTemplateNextPage>(_onNextPage, transformer: restartable());
    on<FinanceInvoiceTemplatePreviousPage>(_onPreviousPage, transformer: restartable());
    on<FinanceInvoiceTemplatePageChanged>(_onPageChanged, transformer: restartable());
    on<FinanceInvoiceTemplateRefresh>(_onRefresh, transformer: restartable());
    on<FinanceInvoiceTemplateDelete>(_onDelete, transformer: restartable());
    on<FinanceInvoiceTemplateSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
  }

  @protected
  final FinanceRepository financeRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(FinanceInvoiceTemplateFetch event, Emitter<FinanceInvoiceTemplateState> emit) async {
    final result = await processRequest(
      () => financeRepository.getInvoiceTemplateList(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(FinanceInvoiceTemplateNextPage event, Emitter<FinanceInvoiceTemplateState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const FinanceInvoiceTemplateRefresh());
    }
  }

  Future<void> _onPreviousPage(
    FinanceInvoiceTemplatePreviousPage event,
    Emitter<FinanceInvoiceTemplateState> emit,
  ) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const FinanceInvoiceTemplateRefresh());
    }
  }

  Future<void> _onPageChanged(
    FinanceInvoiceTemplatePageChanged event,
    Emitter<FinanceInvoiceTemplateState> emit,
  ) async {
    emit(state.copyWith(currentPage: event.page));
    add(const FinanceInvoiceTemplateRefresh());
  }

  FutureOr<void> _onRefresh(FinanceInvoiceTemplateRefresh event, Emitter<FinanceInvoiceTemplateState> emit) {
    emit(state.copyWith(data: []));
    add(const FinanceInvoiceTemplateFetch());
  }

  void _onSearchQueryChanged(
    FinanceInvoiceTemplateSearchQueryChanged event,
    Emitter<FinanceInvoiceTemplateState> emit,
  ) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const FinanceInvoiceTemplateRefresh());
      return;
    }
    add(const FinanceInvoiceTemplateFetch());
  }

  Future<void> _onDelete(FinanceInvoiceTemplateDelete event, Emitter<FinanceInvoiceTemplateState> emit) async {
    await processRequest(
      () => financeRepository.deleteFinanceInvoiceTemplate(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const FinanceInvoiceTemplateRefresh());
  }
}
