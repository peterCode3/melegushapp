import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'photo_categories_event.dart';
import 'photo_categories_state.dart';

final class LogisticPhotoCategoriesBloc extends BaseBloc<LogisticPhotoCategoriesEvent, LogisticPhotoCategoriesState> {
  LogisticPhotoCategoriesBloc({required this.logisticRepository}) : super(const LogisticPhotoCategoriesState()) {
    on<LogisticPhotoCategoriesFetch>(_onFetch, transformer: restartable());
    on<LogisticsPhotoCategoriesNextPage>(_onNextPage, transformer: restartable());
    on<LogisticsPhotoCategoriesPreviousPage>(_onPreviousPage, transformer: restartable());
    on<LogisticsPhotoCategoriesPageChanged>(_onPageChanged, transformer: restartable());
  }

  @protected
  final LogisticRepository logisticRepository;

  Future<void> _onFetch(LogisticPhotoCategoriesFetch event, Emitter<LogisticPhotoCategoriesState> emit) async {
    final result = await processRequest(
      () => logisticRepository.getPhotoCategories(page: state.currentPage),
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
      add(const LogisticPhotoCategoriesFetch());
    }
  }

  Future<void> _onPreviousPage(LogisticsPhotoCategoriesPreviousPage event, Emitter<LogisticPhotoCategoriesState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const LogisticPhotoCategoriesFetch());
    }
  }

  Future<void> _onPageChanged(LogisticsPhotoCategoriesPageChanged event, Emitter<LogisticPhotoCategoriesState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const LogisticPhotoCategoriesFetch());
  }
}
