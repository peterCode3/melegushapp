import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'destination_event.dart';
import 'destination_state.dart';

final class LogisticsDestinationBloc extends BaseBloc<LogisticDestinationEvent, LogisticDestinationState> {
  LogisticsDestinationBloc({required this.logisticRepository}) : super(const LogisticDestinationState()) {
    on<LogisticDestinationFetch>(_onFetch, transformer: restartable());
    on<LogisticsDestinationNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsDestinationPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsDestinationPageChanged>(_onPageChanged, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;

  Future<void> _onFetch(LogisticDestinationFetch event, Emitter<LogisticDestinationState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getDestinations(page: state.currentPage),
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
      add(const LogisticDestinationFetch());
    }
  }

  Future<void> _onPreviousPage(LogisticsDestinationPreviousPage event, Emitter<LogisticDestinationState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticDestinationFetch());
    }
  }

  Future<void> _onPageChanged(LogisticsDestinationPageChanged event, Emitter<LogisticDestinationState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticDestinationFetch());
  }
}
