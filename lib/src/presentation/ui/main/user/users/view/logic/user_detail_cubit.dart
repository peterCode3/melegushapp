import 'package:flutter/foundation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

typedef UserDetailState = DataState<UserData>;

final class UserDetailCubit extends BaseCubit<UserDetailState> {
  UserDetailCubit({required this.id, required this.userRepository, UserData? userData})
    : super(UserDetailState(data: userData));

  final int id;
  @protected
  final UserRepository userRepository;

  Future<void> fetch() async {
    final result = await processRequest(
      () => userRepository.getUserData(id),
      loadingHandler: (loading) => emit(state.copyWith(loading: loading)),
      errorHandler: (error, stackTrace) => emit(state.copyWith(error: error)),
    );
    if (result != null) {
      emit(state.copyWith(data: result));
    }
  }
}
