import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'vehicle_task_type_event.dart';

typedef VehicleTaskTypeState = PaginationState<VehicleTaskTypeData>;

final class VehicleTaskTypeBloc extends BaseBloc<VehicleTaskTypeEvent, VehicleTaskTypeState> {
  VehicleTaskTypeBloc({required this.shipmentRepository, required this.loadingHandler})
    : super(const VehicleTaskTypeState()) {
    on<VehicleTaskTypeFetch>(_onFetch, transformer: restartable());
    on<VehicleTaskTypeNextPage>(_onNextPage, transformer: restartable());
    on<VehicleTaskTypePreviousPage>(_onPreviousPage, transformer: restartable());
    on<VehicleTaskTypePageChanged>(_onPageChanged, transformer: restartable());
    on<VehicleTaskTypeRefresh>(_onRefresh, transformer: restartable());
    on<VehicleTaskTypeDelete>(_onDelete, transformer: restartable());
    on<VehicleTaskTypeSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
  }

  @protected
  final ShipmentRepository shipmentRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(VehicleTaskTypeFetch event, Emitter<VehicleTaskTypeState> emit) async {
    emit(state.copyWith(data: []));
    final result = await processRequest(
      () => shipmentRepository.getVehicleTaskTypes(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(VehicleTaskTypeNextPage event, Emitter<VehicleTaskTypeState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const VehicleTaskTypeRefresh());
    }
  }

  Future<void> _onPreviousPage(VehicleTaskTypePreviousPage event, Emitter<VehicleTaskTypeState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const VehicleTaskTypeRefresh());
    }
  }

  Future<void> _onPageChanged(VehicleTaskTypePageChanged event, Emitter<VehicleTaskTypeState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const VehicleTaskTypeRefresh());
  }

  void _onSearchQueryChanged(VehicleTaskTypeSearchQueryChanged event, Emitter<VehicleTaskTypeState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const VehicleTaskTypeRefresh());
      return;
    }
    add(const VehicleTaskTypeFetch());
  }

  FutureOr<void> _onRefresh(VehicleTaskTypeRefresh event, Emitter<VehicleTaskTypeState> emit) {
    emit(state.copyWith(data: []));
    add(const VehicleTaskTypeFetch());
  }

  Future<void> _onDelete(VehicleTaskTypeDelete event, Emitter<VehicleTaskTypeState> emit) async {
    await processRequest(
      () => shipmentRepository.deleteTaskType(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const VehicleTaskTypeRefresh());
  }
}
