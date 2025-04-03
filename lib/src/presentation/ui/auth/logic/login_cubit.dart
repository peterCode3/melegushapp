import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

import 'login_state.dart';

base class LoginCubit extends BaseCubit<LoginState> {
  LoginCubit({required AuthRepository authRepository, required LoadingHandler loadingHandler})
    : _authRepository = authRepository,
      _loadingHandler = loadingHandler,
      super(const LoginState());

  final AuthRepository _authRepository;
  final LoadingHandler _loadingHandler;

  void onUsernameChanged(String value) {
    emit(state.copyWith(usernameInput: UsernameInput.dirty(value)));
  }

  void onPasswordChanged(String value) {
    emit(state.copyWith(passwordInput: UserPasswordInput.dirty(value)));
  }

  Future<void> onLogin() async {
    if (state.isNotValid) return;

    emit(state.copyWith(status: const ProgressStatus.processing()));
    try {
      final result = await processRequest(
        () => _authRepository.login(username: state.usernameInput.value, password: state.passwordInput.value),
        loadingHandler: _loadingHandler.handleLoading,
        throwOnError: true,
      );
      if (result != null) {
        emit(state.copyWith(status: ProgressStatus.success(result)));
      }
    } catch (error, stackTrace) {
      emit(state.copyWith(status: ProgressStatus.failed(error)));
      handleError(error, stackTrace);
    }
  }
}
