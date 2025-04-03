import 'dart:async';
import 'dart:math';

import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/services/network/request/user.dart';
import 'package:melegush/src/utils/log.dart';

import '../model/user_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

final class UserRepository extends BaseRepository {
  UserRepository({required LocalStorageService localStorageService, required ApiService apiService})
    : _localStorageService = localStorageService,
      _apiService = apiService;

  final LocalStorageService _localStorageService;
  final ApiService _apiService;

  final StreamController<UserData?> _userStreamController = StreamController.broadcast();

  @override
  void dispose() {
    _userStreamController.close();
    super.dispose();
  }

  Stream<UserData?> get userStream => _userStreamController.stream;

  void _updateUserData(UserData? userData) {
    _localStorageService.userData = userData;
    _userStreamController.add(userData);
  }

  String generateRandomId() {
    final random = Random();
    return DateTime.now().millisecondsSinceEpoch.toString() + random.nextInt(10000).toString();
  }

  bool isUserAuthorized() {
    return _localStorageService.accessToken != null;
  }

  UserData? getCurrentUser() {
    try {
      return _localStorageService.userData;
    } catch (error) {
      Log.debug(error);
    }
    return null;
  }

  Future<UserData> getProfile() async {
    try {
      final responseData = await _apiService.getUserProfile();
      _updateUserData(responseData);
      return responseData;
    } catch (error, stackTrace) {
      throw transformError(error, stackTrace);
    }
  }

  Future<void> userUnauthorized() async {
    await Future.wait<void>([_localStorageService.clearData()]);
    _userStreamController.add(null);
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _apiService.changePassword(
      ChangePasswordRequest(oldPassword: oldPassword, newPassword: newPassword, confirmPassword: confirmPassword),
    );
  }
}
