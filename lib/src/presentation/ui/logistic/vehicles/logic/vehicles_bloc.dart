import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'vehicles_event.dart';
import 'vehicles_state.dart';

final class LogisticsVehiclesBloc extends BaseBloc<LogisticsVehiclesEvent, LogisticVehiclesState> {
  LogisticsVehiclesBloc({required this.logisticRepository}) : super(const LogisticVehiclesState()) {
    on<LogisticVehiclesFetch>(_onFetch, transformer: restartable());
    on<LogisticsVehiclesNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsVehiclesPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsVehiclesPageChanged>(_onPageChanged, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;

  Future<void> _onFetch(LogisticVehiclesFetch event, Emitter<LogisticVehiclesState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getVehicles(page: state.currentPage),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(LogisticsVehiclesNextPage event, Emitter<LogisticVehiclesState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticVehiclesFetch());
    }
  }

  Future<void> _onPreviousPage(LogisticsVehiclesPreviousPage event, Emitter<LogisticVehiclesState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticVehiclesFetch());
    }
  }

  Future<void> _onPageChanged(LogisticsVehiclesPageChanged event, Emitter<LogisticVehiclesState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticVehiclesFetch());
  }
}
