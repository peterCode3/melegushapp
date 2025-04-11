import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

import 'photo_categories_event.dart';

typedef LogisticPhotoCategoriesState = PaginationState<LogisticPhotoCategoryData>;

final class LogisticPhotoCategoriesBloc extends BaseBloc<LogisticPhotoCategoriesEvent, LogisticPhotoCategoriesState> {
  LogisticPhotoCategoriesBloc({required this.logisticRepository, required this.loadingHandler})
    : super(const LogisticPhotoCategoriesState()) {
    on<LogisticPhotoCategoriesFetch>(_onFetch, transformer: restartable());
    on<LogisticsPhotoCategoriesNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsPhotoCategoriesPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsPhotoCategoriesPageChanged>(_onPageChanged, transformer: restartable());
    on<LogisticPhotoCategoriesRefresh>(_onRefresh, transformer: restartable());
    on<LogisticPhotoCategoriesSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<LogisticPhotoCategoriesDeleted>(_onDeleted, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(LogisticPhotoCategoriesFetch event, Emitter<LogisticPhotoCategoriesState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getPhotoCategories(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(LogisticsPhotoCategoriesNextPage event, Emitter<LogisticPhotoCategoriesState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const LogisticPhotoCategoriesRefresh());
    }
  }

  Future<void> _onPreviousPage(
    LogisticsPhotoCategoriesPreviousPage event,
    Emitter<LogisticPhotoCategoriesState> emit,
  ) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticPhotoCategoriesRefresh());
    }
  }

  Future<void> _onPageChanged(
    LogisticsPhotoCategoriesPageChanged event,
    Emitter<LogisticPhotoCategoriesState> emit,
  ) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticPhotoCategoriesRefresh());
  }

  FutureOr<void> _onRefresh(LogisticPhotoCategoriesRefresh event, Emitter<LogisticPhotoCategoriesState> emit) {
    emit(state.copyWith(data: []));
    add(const LogisticPhotoCategoriesFetch());
  }

  void _onSearchQueryChanged(
    LogisticPhotoCategoriesSearchQueryChanged event,
    Emitter<LogisticPhotoCategoriesState> emit,
  ) {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const LogisticPhotoCategoriesRefresh());
      return;
    }
    add(const LogisticPhotoCategoriesFetch());
  }

  Future<void> _onDeleted(LogisticPhotoCategoriesDeleted event, Emitter<LogisticPhotoCategoriesState> emit) async {
    await processRequest(
      () => logisticRepository.deletePhotoCategory(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const LogisticPhotoCategoriesRefresh());
  }
}
