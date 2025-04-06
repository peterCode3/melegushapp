import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/subscription_mixin.dart';

import 'user_profile_event.dart';
import 'user_profile_state.dart';

final class UserProfileBloc extends BaseBloc<UserProfileEvent, UserProfileState>
    with HydratedMixin, StreamSubscriptionMixin {
  UserProfileBloc({required this.authRepository})
    : super(
        UserProfileState(isUserAuthorized: authRepository.isUserAuthorized(), data: authRepository.getCurrentUser()),
      ) {
    hydrate();

    on<FetchUserProfile>(_onFetchUserProfile, transformer: droppable());
    on<UserProfileUpdated>(_onUserProfileUpdated, transformer: sequential());
    on<UserLoggedIn>(_onUserLoggedIn, transformer: droppable());
    on<UserLoggedOut>(_onUserLoggedOut, transformer: droppable());

    addSubscription(
      authRepository.userStream.distinct().listen((event) {
        add(UserProfileUpdated(event));
      }),
    );
  }

  final AuthRepository authRepository;

  @override
  Future<void> close() async {
    cancelAllSubscriptions();
    return super.close();
  }

  FutureOr<void> _onFetchUserProfile(FetchUserProfile event, Emitter<UserProfileState> emit) async {
    final result = await processRequest(
      authRepository.getProfile,
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }

  FutureOr<void> _onUserProfileUpdated(UserProfileUpdated event, Emitter<UserProfileState> emit) async {
    emit(state.copyWith(data: event.userData));
    add(const FetchUserProfile());
  }

  FutureOr<void> _onUserLoggedIn(UserLoggedIn event, Emitter<UserProfileState> emit) async {
    emit(state.copyWith(isUserAuthorized: true, data: event.userData));
    add(const FetchUserProfile());
  }

  FutureOr<void> _onUserLoggedOut(UserLoggedOut event, Emitter<UserProfileState> emit) async {
    HydratedBloc.storage.clear();
    await processRequest<void>(authRepository.userUnauthorized);
    emit(const UserProfileState(isUserAuthorized: false));
  }

  @override
  UserProfileState? fromJson(Map<String, dynamic> json) {
    try {
      if (json.containsKey('isUserAuthorized')) {
        UserProfileData? userData;
        if (json case {'user': Map<String, dynamic> userJson}) {
          userData = UserProfileData.fromJson(userJson);
        }

        return UserProfileState(isUserAuthorized: json['isUserAuthorized'] == true, data: userData);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(UserProfileState state) {
    return {'isUserAuthorized': state.isUserAuthorized, 'user': state.data?.toJson()};
  }
}
