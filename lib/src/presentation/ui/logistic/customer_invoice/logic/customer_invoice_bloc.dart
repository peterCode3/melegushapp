import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'customer_invoice_event.dart';
import 'customer_invoice_state.dart';

final class LogisticCustomerInvoiceBloc extends BaseBloc<LogisticCustomerInvoiceEvent, LogisticCustomerInvoiceState> {
  LogisticCustomerInvoiceBloc({required this.logisticRepository}) : super(const LogisticCustomerInvoiceState()) {
    on<LogisticCustomerInvoiceFetch>(_onFetch, transformer: restartable());
    on<LogisticsCustomerInvoiceNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsCustomerInvoicePreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsCustomerInvoicePageChanged>(_onPageChanged, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;

  Future<void> _onFetch(LogisticCustomerInvoiceFetch event, Emitter<LogisticCustomerInvoiceState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getCustomerInvoice(page: state.currentPage),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(LogisticsCustomerInvoiceNextPage event, Emitter<LogisticCustomerInvoiceState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticCustomerInvoiceFetch());
    }
  }

  Future<void> _onPreviousPage(LogisticsCustomerInvoicePreviousPage event, Emitter<LogisticCustomerInvoiceState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticCustomerInvoiceFetch());
    }
  }

  Future<void> _onPageChanged(LogisticsCustomerInvoicePageChanged event, Emitter<LogisticCustomerInvoiceState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticCustomerInvoiceFetch());
  }
}
