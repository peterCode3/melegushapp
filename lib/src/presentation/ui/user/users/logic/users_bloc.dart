import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:stream_transform/stream_transform.dart';

import 'users_event.dart';
import 'users_state.dart';

final class UsersBloc extends BaseBloc<UsersEvent, UsersState> {
  UsersBloc({required this.userRepository, required this.loadingHandler}) : super(const UsersState()) {
    on<UsersFetch>(_onFetch, transformer: restartable());
    on<UsersFilterFetch>(_onFilterFetch, transformer: restartable());
    on<UsersRefresh>(_onRefresh, transformer: restartable());
    on<UsersNextPage>(_onNextPage, transformer: restartable());
    on<UsersPreviousPage>(_onPreviousPage, transformer: restartable());
    on<UsersPageChanged>(_onPageChanged, transformer: restartable());
    on<UsersSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: (events, mapper) {
        return events.throttle(const Duration(milliseconds: 1000), trailing: true).switchMap(mapper);
      },
    );
    on<UsersFilterChanged>(_onFilterChanged, transformer: restartable());
    on<UsersDeleted>(_onDeleted, transformer: restartable());
  }

  @protected
  final UserRepository userRepository;
  final LoadingHandler loadingHandler;

  Future<void> _onFetch(UsersFetch event, Emitter<UsersState> emit) async {
    final result = await processRequest(
      () => userRepository.getUsers(
        page: state.currentPage,
        searchQuery: state.searchQuery,
        status: state.filter.status,
        types: state.filter.types,
        groups: state.filter.groups.map((e) => e.id),
      ),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onFilterFetch(UsersFilterFetch event, Emitter<UsersState> emit) async {
    final result = await processRequest(
      userRepository.getUsersFilter,
      loadingHandler: (loading) => emit(state.copyWith(filterData: state.filterData.copyWith(loading: loading))),
      errorHandler: (error, stackTrace) => emit(state.copyWith(filterData: state.filterData.copyWith(error: error))),
    );
    if (result != null) {
      emit(state.copyWith(filterData: DataState(data: result)));
    }
  }

  Future<void> _onRefresh(UsersRefresh event, Emitter<UsersState> emit) async {
    emit(state.copyWith(data: []));
    add(const UsersFetch());
  }

  Future<void> _onNextPage(UsersNextPage event, Emitter<UsersState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const UsersRefresh());
    }
  }

  Future<void> _onPreviousPage(UsersPreviousPage event, Emitter<UsersState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const UsersRefresh());
    }
  }

  Future<void> _onPageChanged(UsersPageChanged event, Emitter<UsersState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const UsersRefresh());
  }

  Future<void> _onSearchQueryChanged(UsersSearchQueryChanged event, Emitter<UsersState> emit) async {
    final searchQuery = event.query.trim();
    if (searchQuery == state.searchQuery) return;

    emit(state.copyWith(searchQuery: event.query, currentPage: 1));
    if (searchQuery.isEmpty) {
      add(const UsersRefresh());
      return;
    }
    add(const UsersFetch());
  }

  Future<void> _onFilterChanged(UsersFilterChanged event, Emitter<UsersState> emit) async {
    if (state.filter == event.filter) return;

    emit(state.copyWith(filter: event.filter, currentPage: 1, data: []));
    add(const UsersFetch());
  }

  Future<void> _onDeleted(UsersDeleted event, Emitter<UsersState> emit) async {
    await processRequest(
      () => userRepository.deleteUser(event.id),
      loadingHandler: loadingHandler.handleLoading,
      throwOnError: true,
    );
    add(const UsersRefresh());
  }
}
