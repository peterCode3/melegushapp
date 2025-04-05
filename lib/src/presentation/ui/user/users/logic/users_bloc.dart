import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import 'users_event.dart';
import 'users_state.dart';

final class UsersBloc extends BaseBloc<UsersEvent, UsersState> {
  UsersBloc({required this.userRepository}) : super(const UsersState()) {
    on<UsersFetch>(_onFetch, transformer: restartable());
    on<UsersNextPage>(_onNextPage, transformer: restartable());
    on<UsersPreviousPage>(_onPreviousPage, transformer: restartable());
    on<UsersPageChanged>(_onPageChanged, transformer: restartable());
  }

  @protected
  final UserRepository userRepository;

  Future<void> _onFetch(UsersFetch event, Emitter<UsersState> emit) async {
    emit(state.copyWith(data: []));
    final result = await processRequest(
      () => userRepository.getUsers(page: state.currentPage),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result.results, metadata: result.page));
    }
  }

  Future<void> _onNextPage(UsersNextPage event, Emitter<UsersState> emit) async {
    if (state.currentPage < state.metadata.totalPages) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
      add(const UsersFetch());
    }
  }

  Future<void> _onPreviousPage(UsersPreviousPage event, Emitter<UsersState> emit) async {
    if (state.currentPage > 1) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
      add(const UsersFetch());
    }
  }

  Future<void> _onPageChanged(UsersPageChanged event, Emitter<UsersState> emit) async {
    emit(state.copyWith(currentPage: event.page));
    add(const UsersFetch());
  }
}
