import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'shipment_company_event.dart';

typedef ShipmentCompanyState = PaginationState<ShipmentCompanyData>;

final class ShipmentCompanyBloc extends BaseBloc<ShipmentCompanyEvent, ShipmentCompanyState> {
  ShipmentCompanyBloc({required this.shipmentRepository, required this.loadingHandler})
    : super(const ShipmentCompanyState()) {
    on<ShipmentCompanyFetch>(_onFetch, transformer: restartable());
    on<ShipmentCompanyNextPage>(_onNextPage, transformer: restartable());
    on<ShipmentCompanyPreviousPage>(_onPreviousPage, transformer: restartable());
    on<ShipmentCompanyPageChanged>(_onPageChanged, transformer: restartable());
    on<ShipmentCompanyRefresh>(_onRefresh, transformer: restartable());
    on<ShipmentCompanyDelete>(_onDelete, transformer: restartable());
    on<ShipmentCompanySearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
  }

  @protected
  final ShipmentRepository shipmentRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(ShipmentCompanyFetch event, Emitter<ShipmentCompanyState> emit) async {
    emit(state.copyWith(data: []));
    final result = await processRequest(
      () => shipmentRepository.getShipmentsCompany(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(ShipmentCompanyNextPage event, Emitter<ShipmentCompanyState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const ShipmentCompanyRefresh());
    }
  }

  Future<void> _onPreviousPage(ShipmentCompanyPreviousPage event, Emitter<ShipmentCompanyState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const ShipmentCompanyRefresh());
    }
  }

  Future<void> _onPageChanged(ShipmentCompanyPageChanged event, Emitter<ShipmentCompanyState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const ShipmentCompanyRefresh());
  }

  void _onSearchQueryChanged(ShipmentCompanySearchQueryChanged event, Emitter<ShipmentCompanyState> emit) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const ShipmentCompanyRefresh());
      return;
    }
    add(const ShipmentCompanyFetch());
  }

  FutureOr<void> _onRefresh(ShipmentCompanyRefresh event, Emitter<ShipmentCompanyState> emit) {
    emit(state.copyWith(data: []));
    add(const ShipmentCompanyFetch());
  }

  Future<void> _onDelete(ShipmentCompanyDelete event, Emitter<ShipmentCompanyState> emit) async {
    await processRequest(
      () => shipmentRepository.deleteShipmentCompany(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const ShipmentCompanyRefresh());
  }
}
