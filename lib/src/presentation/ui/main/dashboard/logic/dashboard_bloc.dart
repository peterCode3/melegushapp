import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'dashboard_event.dart';
import 'dashboard_state.dart';

final class DashboardBloc extends BaseBloc<DashboardEvent, DashboardState> {
  DashboardBloc({required this.dashboardRepository}) : super(const DashboardState()) {
    on<DashboardFetch>(_onFetch, transformer: restartable());
  }

  @protected
  final DashboardRepository dashboardRepository;

  Future<void> _onFetch(DashboardFetch event, Emitter<DashboardState> emit) async {
    emit(const DashboardState());
    final result = await processRequest(
      dashboardRepository.getDashboard,
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
