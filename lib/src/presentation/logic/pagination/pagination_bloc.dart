import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';
import 'package:stream_transform/stream_transform.dart';

class PaginationListResult<T> extends Equatable {
  const PaginationListResult({required this.page, required this.results});

  final PageMetadata page;
  final List<T> results;

  @override
  List<Object?> get props => [page, results];
}

abstract base class PaginationListBloc<T extends Object> extends BaseBloc<PaginationListEvent, PaginationState<T>> {
  PaginationListBloc([PaginationState<T>? initialState]) : super(initialState ?? PaginationState<T>()) {
    on<PaginationListFetch>(_onFetch, transformer: restartable());
    on<PaginationListRefresh>(_onRefresh, transformer: restartable());
    on<PaginationListLoadMore>(_onLoadMore, transformer: droppable());
    on<PaginationListSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
  }

  Future<void> _onFetch(PaginationListFetch event, Emitter<PaginationState> emit) async {
    final result = await processRequest(
      () => fetchData(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: [...state.data, ...result.results], metadata: result.page));
    }
  }

  Future<void> _onRefresh(PaginationListRefresh event, Emitter<PaginationState> emit) async {
    emit(PaginationState<T>());
    add(const PaginationListFetch());
  }

  Future<void> _onLoadMore(PaginationListLoadMore event, Emitter<PaginationState> emit) async {
    if (state.loading || state.metadata.totalPages <= state.currentPage) return;
    emit(state.copyWith(currentPage: state.metadata.current + 1));
    add(const PaginationListFetch());
  }

  Future<void> _onSearchQueryChanged(PaginationListSearchQueryChanged event, Emitter<PaginationState> emit) async {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    if (searchQuery.isEmpty) {
      add(const PaginationListRefresh());
      return;
    }

    emit(PaginationState<T>(searchQuery: event.query));
    add(const PaginationListFetch());
  }

  Future<PaginationListResult<T>> fetchData({required int page, required String searchQuery});
}
