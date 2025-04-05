import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'groups_event.dart';
import 'groups_state.dart';

final class UserGroupsBloc extends BaseBloc<UserGroupsEvent, UserGroupsState> {
  UserGroupsBloc({required this.userRepository}) : super(const UserGroupsState()) {
    on<UserGroupsFetch>(_onFetch, transformer: restartable());
    on<UserGroupsNextPage>(_onNextPage, transformer: restartable());
    on<UserGroupsPreviousPage>(_onPreviousPage, transformer: restartable());
    on<UserGroupsPageChanged>(_onPageChanged, transformer: restartable());
  }

  @protected
  final UserRepository userRepository;

  Future<void> _onFetch(UserGroupsFetch event, Emitter<UserGroupsState> emit) async {
    emit(state.copyWith(data: []));
    final result = await processRequest(
      () => userRepository.getGroups(page: state.currentPage),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(UserGroupsNextPage event, Emitter<UserGroupsState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const UserGroupsFetch());
    }
  }

  Future<void> _onPreviousPage(UserGroupsPreviousPage event, Emitter<UserGroupsState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const UserGroupsFetch());
    }
  }

  Future<void> _onPageChanged(UserGroupsPageChanged event, Emitter<UserGroupsState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const UserGroupsFetch());
  }
}
