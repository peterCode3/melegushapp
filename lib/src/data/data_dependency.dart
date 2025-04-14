import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart' hide Environment;
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/network/interceptors.dart';

@module
abstract class DataDependency {
  @preResolve
  @lazySingleton
  Future<LocalStorageService> providesLocalStorageService() async {
    SharedPreferencesWithCache preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    return LocalStorageService(preferences);
  }

  @lazySingleton
  ApiService providesApiService(AppEnvironment environment, LocalStorageService localStorageService) {
    final BaseOptions baseOptions = BaseOptions(
      baseUrl: '${environment.apiBaseUrl}/api',
      connectTimeout: const Duration(minutes: 1),
      receiveTimeout: const Duration(minutes: 1),
      sendTimeout: const Duration(minutes: 1),
      headers: {Headers.acceptHeader: Headers.jsonContentType, Headers.contentTypeHeader: Headers.jsonContentType},
    );

    final dioClient = Dio(baseOptions);
    final refreshDioClient = Dio(baseOptions);
    if (kDebugMode) {
      refreshDioClient.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
    }

    dioClient.interceptors.addAll([
      ApiInterceptor(logEnabled: kDebugMode, localStorageService: localStorageService, dioClient: refreshDioClient),
    ]);

    return ApiService(dioClient);
  }
}
