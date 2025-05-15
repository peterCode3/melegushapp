import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:stream_transform/stream_transform.dart';

import 'vehicle_list_event.dart';
import 'vehicle_list_state.dart';

final class LogisticVehicleListBloc extends BaseBloc<LogisticVehicleListEvent, LogisticVehicleListState> {
  LogisticVehicleListBloc({required this.logisticRepository}) : super(const LogisticVehicleListState()) {
    on<LogisticVehicleListFetch>(_onFetch, transformer: restartable());
    on<LogisticVehicleListFetchFilter>(_onFetchFilter, transformer: restartable());
    on<LogisticVehicleListRefresh>(_onRefresh, transformer: restartable());
    on<LogisticVehicleListLoadMore>(_onLoadMore, transformer: droppable());
    on<LogisticVehicleListSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<LogisticVehicleListFilterChanged>(_onFilterChanged);
  }

  @protected
  final LogisticRepository logisticRepository;

  Future<void> _onFetch(LogisticVehicleListFetch event, Emitter<LogisticVehicleListState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getVehicles(
        page: state.currentPage,
        searchQuery: state.searchQuery,
        destination: state.filter.destination,
        status: state.filter.status,
      ),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: [...state.data, ...result.results], metadata: result.page));
    }
  }

  Future<void> _onFetchFilter(LogisticVehicleListFetchFilter event, Emitter<LogisticVehicleListState> emit) async {
    final result = await processRequest(
      logisticRepository.getVehicleFilterData,
      loadingHandler: (loading) => emit(state.copyWith(filterData: state.filterData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(filterData: state.filterData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(filterData: DataState(data: result)));
    }
  }

  Future<void> _onRefresh(LogisticVehicleListRefresh event, Emitter<LogisticVehicleListState> emit) async {
    emit(LogisticVehicleListState(filterData: state.filterData, filter: state.filter));
    add(const LogisticVehicleListFetch());
    add(const LogisticVehicleListFetchFilter());
  }

  Future<void> _onLoadMore(LogisticVehicleListLoadMore event, Emitter<LogisticVehicleListState> emit) async {
    if (state.loading || state.metadata.totalPages <= state.currentPage) return;
    emit(state.copyWith(currentPage: state.metadata.current + 1));
    add(const LogisticVehicleListFetch());
  }

  Future<void> _onSearchQueryChanged(
    LogisticVehicleListSearchQueryChanged event,
    Emitter<LogisticVehicleListState> emit,
  ) async {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    if (searchQuery.isEmpty) {
      add(const LogisticVehicleListRefresh());
      return;
    }

    emit(LogisticVehicleListState(searchQuery: event.query, filterData: state.filterData, filter: state.filter));
    add(const LogisticVehicleListFetch());
  }

  Future<void> _onFilterChanged(LogisticVehicleListFilterChanged event, Emitter<LogisticVehicleListState> emit) async {
    if (event.filter == state.filter) return;

    emit(state.copyWith(filter: event.filter, data: []));
    add(const LogisticVehicleListFetch());
  }
}
