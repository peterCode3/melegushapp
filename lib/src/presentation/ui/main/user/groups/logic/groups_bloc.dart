import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:stream_transform/stream_transform.dart';

import 'groups_event.dart';
import 'groups_state.dart';

final class UserGroupsBloc extends BaseBloc<UserGroupsEvent, UserGroupsState> {
  UserGroupsBloc({required this.userRepository, required this.loadingHandler}) : super(const UserGroupsState()) {
    on<UserGroupsFetch>(_onFetch, transformer: restartable());
    on<UserGroupsRefresh>(_onRefresh, transformer: restartable());
    on<UserGroupsSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<UserGroupsNextPage>(_onNextPage, transformer: restartable());
    on<UserGroupsPreviousPage>(_onPreviousPage, transformer: restartable());
    on<UserGroupsPageChanged>(_onPageChanged, transformer: restartable());
    on<UserGroupsDeleted>(_onDeleted, transformer: restartable());
  }

  @protected
  final UserRepository userRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(UserGroupsFetch event, Emitter<UserGroupsState> emit) async {
    final result = await processRequest(
      () => userRepository.getGroups(page: state.currentPage, searchQuery: state.searchQuery),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onRefresh(UserGroupsRefresh event, Emitter<UserGroupsState> emit) async {
    emit(state.copyWith(data: []));
    add(const UserGroupsFetch());
  }

  Future<void> _onSearchQueryChanged(UserGroupsSearchQueryChanged event, Emitter<UserGroupsState> emit) async {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const UserGroupsRefresh());
      return;
    }
    add(const UserGroupsFetch());
  }

  Future<void> _onNextPage(UserGroupsNextPage event, Emitter<UserGroupsState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const UserGroupsRefresh());
    }
  }

  Future<void> _onPreviousPage(UserGroupsPreviousPage event, Emitter<UserGroupsState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const UserGroupsRefresh());
    }
  }

  Future<void> _onPageChanged(UserGroupsPageChanged event, Emitter<UserGroupsState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const UserGroupsRefresh());
  }

  Future<void> _onDeleted(UserGroupsDeleted event, Emitter<UserGroupsState> emit) async {
    await processRequest(
      () => userRepository.deleteGroup(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const UserGroupsRefresh());
  }
}
