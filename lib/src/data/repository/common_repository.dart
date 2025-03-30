import 'dart:async';
import 'dart:io';

import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/constants.dart';
import 'package:url_launcher/url_launcher_string.dart';

final class CommonRepository extends BaseRepository {
  CommonRepository({required LocalStorageService localStorageService, required ApiService apiService})
    : _localStorageService = localStorageService,
      _apiService = apiService;

  final LocalStorageService _localStorageService;
  final ApiService _apiService;

  String? getLanguageCode() {
    return _localStorageService.languageCode;
  }

  void updateLanguageCode(String languageCode) {
    _localStorageService.languageCode = languageCode;
  }

  Future<void> redirectToStore() async {
    String storeDeeplinkUrl;
    String storeUniversalUrl;

    if (Platform.isAndroid) {
      storeDeeplinkUrl = AppConstants.playStoreDeepLink;
      storeUniversalUrl = AppConstants.playStoreUniversalLink;
    } else if (Platform.isIOS) {
      storeDeeplinkUrl = AppConstants.appStoreDeepLink;
      storeUniversalUrl = AppConstants.appStoreUniversalLink;
    } else {
      throw UnsupportedError('Platform not supported!');
    }

    bool canLaunchUrl = await canLaunchUrlString(storeDeeplinkUrl);
    if (canLaunchUrl) {
      launchUrlString(storeDeeplinkUrl, mode: LaunchMode.externalNonBrowserApplication);
    } else {
      launchUrlString(storeUniversalUrl, mode: LaunchMode.externalApplication);
    }
  }
}
