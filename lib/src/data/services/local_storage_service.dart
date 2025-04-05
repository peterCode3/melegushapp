import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/user_model.dart';

class LocalStorageService {
  LocalStorageService(this._preferences);

  final SharedPreferencesWithCache _preferences;

  Future<void> clearData() async {
    final languageCode = this.languageCode;
    await _preferences.clear();
    this.languageCode = languageCode;
  }

  String? get languageCode => _preferences.getString('language_code');

  set languageCode(String? value) {
    if (value == null) {
      _preferences.remove('language_code');
      return;
    }
    _preferences.setString('language_code', value);
  }

  String? get accessToken => _preferences.getString('access_token');

  set accessToken(String? value) {
    if (value == null) {
      _preferences.remove('access_token');
      return;
    }
    _preferences.setString('access_token', value);
  }

  String? get refreshToken => _preferences.getString('refresh_token');

  set refreshToken(String? value) {
    if (value == null) {
      _preferences.remove('refresh_token');
      return;
    }
    _preferences.setString('refresh_token', value);
  }

  UserProfileData? get userData {
    String? userDataJson = _preferences.getString('user');
    if (userDataJson != null) {
      return UserProfileData.fromJson(jsonDecode(userDataJson) as Map<String, dynamic>);
    }
    return null;
  }

  set userData(UserProfileData? value) {
    if (value == null) {
      _preferences.remove('user');
      return;
    }
    _preferences.setString('user', jsonEncode(value.toJson()));
  }
}
