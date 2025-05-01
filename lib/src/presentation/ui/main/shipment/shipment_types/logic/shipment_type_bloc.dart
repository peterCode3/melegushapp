import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'shipment_type_event.dart';

typedef ShipmentTypeState = PaginationState<ShipmentTypeData>;

final class ShipmentTypeBloc extends BaseBloc<ShipmentTypeEvent, ShipmentTypeState> {
  ShipmentTypeBloc({required this.shipmentRepository, required this.loadingHandler})
    : super(const ShipmentTypeState()) {
    on<ShipmentTypeFetch>(_onFetch, transformer: restartable());
    on<ShipmentTypeNextPage>(_onNextPage, transformer: restartable());
    on<ShipmentTypePreviousPage>(_onPreviousPage, transformer: restartable());
    on<ShipmentTypePageChanged>(_onPageChanged, transformer: restartable());
    on<ShipmentTypeRefresh>(_onRefresh, transformer: restartable());
    on<ShipmentTypeDelete>(_onDelete, transformer: restartable());
    on<ShipmentTypeSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
  }

  @protected
  final ShipmentRepository shipmentRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(ShipmentTypeFetch event, Emitter<ShipmentTypeState> emit) async {
    emit(state.copyWith(data: []));
    final result = await processRequest(
      () => shipmentRepository.getShipmentsTypes(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(ShipmentTypeNextPage event, Emitter<ShipmentTypeState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const ShipmentTypeRefresh());
    }
  }

  Future<void> _onPreviousPage(ShipmentTypePreviousPage event, Emitter<ShipmentTypeState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const ShipmentTypeRefresh());
    }
  }

  Future<void> _onPageChanged(ShipmentTypePageChanged event, Emitter<ShipmentTypeState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const ShipmentTypeRefresh());
  }

  void _onSearchQueryChanged(ShipmentTypeSearchQueryChanged event, Emitter<ShipmentTypeState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const ShipmentTypeRefresh());
      return;
    }
    add(const ShipmentTypeFetch());
  }

  FutureOr<void> _onRefresh(ShipmentTypeRefresh event, Emitter<ShipmentTypeState> emit) {
    emit(state.copyWith(data: []));
    add(const ShipmentTypeFetch());
  }

  Future<void> _onDelete(ShipmentTypeDelete event, Emitter<ShipmentTypeState> emit) async {
    await processRequest(
      () => shipmentRepository.deleteShipmentType(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const ShipmentTypeRefresh());
  }
}
