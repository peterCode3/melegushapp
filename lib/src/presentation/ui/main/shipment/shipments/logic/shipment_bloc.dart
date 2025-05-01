import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'shipment_event.dart';

typedef ShipmentsState = PaginationState<ShipmentData>;

final class ShipmentsBloc extends BaseBloc<ShipmentsEvent, ShipmentsState> {
  ShipmentsBloc({required this.shipmentRepository, required this.loadingHandler}) : super(const ShipmentsState()) {
    on<ShipmentFetch>(_onFetch, transformer: restartable());
    on<ShipmentNextPage>(_onNextPage, transformer: restartable());
    on<ShipmentPreviousPage>(_onPreviousPage, transformer: restartable());
    on<ShipmentPageChanged>(_onPageChanged, transformer: restartable());
    on<ShipmentRefresh>(_onRefresh, transformer: restartable());
    on<ShipmentDeleted>(_onDeleted, transformer: sequential());
    on<ShipmentSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
  }

  @protected
  final ShipmentRepository shipmentRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(ShipmentFetch event, Emitter<ShipmentsState> emit) async {
    emit(state.copyWith(data: []));
    final result = await processRequest(
      () => shipmentRepository.getShipments(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(ShipmentNextPage event, Emitter<ShipmentsState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const ShipmentRefresh());
    }
  }

  Future<void> _onPreviousPage(ShipmentPreviousPage event, Emitter<ShipmentsState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const ShipmentRefresh());
    }
  }

  Future<void> _onPageChanged(ShipmentPageChanged event, Emitter<ShipmentsState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const ShipmentRefresh());
  }

  void _onSearchQueryChanged(ShipmentSearchQueryChanged event, Emitter<ShipmentsState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const ShipmentRefresh());
      return;
    }
    add(const ShipmentFetch());
  }

  FutureOr<void> _onRefresh(ShipmentRefresh event, Emitter<ShipmentsState> emit) {
    emit(state.copyWith(data: []));
    add(const ShipmentFetch());
  }

  Future<void> _onDeleted(ShipmentDeleted event, Emitter<ShipmentsState> emit) async {
    await processRequest(
      () => shipmentRepository.deleteShipment(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const ShipmentRefresh());
  }
}
