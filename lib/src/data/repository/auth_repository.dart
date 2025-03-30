import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

import '../services/network/request/auth.dart';
import '../services/network/response/auth.dart';

final class AuthRepository extends BaseRepository {
  AuthRepository({
    required LocalStorageService localStorageService,
    required ApiService apiService,
    required AppEnvironment environment,
  }) : _localStorageService = localStorageService,
       _apiService = apiService,
       _environment = environment;

  final LocalStorageService _localStorageService;
  final ApiService _apiService;
  final AppEnvironment _environment;

  void _onUserAuthenticated(AuthSuccessResponse response) {
    _localStorageService.accessToken = response.access;
    _localStorageService.refreshToken = response.refresh;
    _localStorageService.userData = response.user;
  }

  Future<UserData> login({required String username, required String password}) async {
    final responseData = await _apiService.userLogin(LoginRequest(username: username, password: password));
    _onUserAuthenticated(responseData);
    return responseData.user;
  }
}
