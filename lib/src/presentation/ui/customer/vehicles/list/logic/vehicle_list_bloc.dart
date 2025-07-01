import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'vehicle_list_event.dart';

typedef LogisticVehicleStatusListState = ListState<LogisticVehicleData>;

final class LogisticVehicleStatusListBloc
    extends BaseBloc<LogisticVehicleStatusListEvent, LogisticVehicleStatusListState> {
  LogisticVehicleStatusListBloc({
    required this.type,
    required this.logisticRepository,
  }) : super(const LogisticVehicleStatusListState()) {
    on<LogisticVehicleStatusListFetch>(_onFetch, transformer: restartable());
    on<LogisticVehicleStatusListRefresh>(_onRefresh, transformer: restartable());
  }

  final String type;
  @protected
  final LogisticRepository logisticRepository;

  Future<void> _onFetch(LogisticVehicleStatusListFetch event, Emitter<LogisticVehicleStatusListState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getVehicleStatusList(type),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.vehicles));
    }
  }

  Future<void> _onRefresh(LogisticVehicleStatusListRefresh event, Emitter<LogisticVehicleStatusListState> emit) async {
    emit(LogisticVehicleStatusListState());
    add(const LogisticVehicleStatusListFetch());
  }
}
