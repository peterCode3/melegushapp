import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/log.dart';

import '../services/network/request/auth.dart';
import '../services/network/response/auth.dart';

final class AuthRepository extends BaseRepository {
  AuthRepository({required LocalStorageService localStorageService, required ApiService apiService})
    : _localStorageService = localStorageService,
      _apiService = apiService;

  final LocalStorageService _localStorageService;
  final ApiService _apiService;

  final StreamController<UserProfileData?> _userStreamController = StreamController.broadcast();

  @override
  void dispose() {
    _userStreamController.close();
    super.dispose();
  }

  Stream<UserProfileData?> get userStream => _userStreamController.stream;

  void _onUserAuthenticated(AuthSuccessResponse response) {
    _localStorageService.accessToken = response.access;
    _localStorageService.refreshToken = response.refresh;
    _updateUserData(response.user);
  }

  void _updateUserData(UserProfileData? userData) {
    _localStorageService.userData = userData;
    _userStreamController.add(userData);
  }

  bool isUserAuthorized() {
    return _localStorageService.accessToken != null;
  }

  UserProfileData? getCurrentUser() {
    try {
      return _localStorageService.userData;
    } catch (error) {
      Log.debug(error);
    }
    return null;
  }

  Future<UserProfileData> login({required String username, required String password}) async {
    final responseData = await _apiService.userLogin(LoginRequest(username: username, password: password));
    _onUserAuthenticated(responseData);
    return responseData.user;
  }

  Future<UserProfileData> getProfile() async {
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

  Future<void> updateUserProfile({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String phone,
    XFile? avatarFile,
    int? avatarId,
  }) async {
    if (avatarFile != null) {
      final attachment = await _apiService.uploadFile('avatar', avatarFile);
      avatarId = attachment.id;
    }
    await _apiService.updateProfile(
      UpdateProfileRequest(
        id: _localStorageService.userData!.id,
        firstName: firstName,
        lastName: lastName,
        fullName: [firstName, lastName].join(' ').trim(),
        username: username,
        email: email,
        phone: phone,
        avatar: avatarId,
      ),
      avatarId == null && avatarFile == null,
    );
  }
}
