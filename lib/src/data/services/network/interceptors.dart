import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io' as io;

import 'package:dio/dio.dart';
import 'package:melegush/src/core/core.dart';

import '../local_storage_service.dart';

class ApiInterceptor extends QueuedInterceptorsWrapper {
  ApiInterceptor({required this.logEnabled, required this.localStorageService, required this.dioClient});

  final bool logEnabled;
  final LocalStorageService localStorageService;
  final Dio dioClient;

  static const _titleSeparator = '══════════════════════════════════════════════════';
  static const _encoder = JsonEncoder.withIndent('  ');

  void _printRequest(Object? value, [String prefix = '']) => _print(value, prefix);

  void _printError(Object? value, [String prefix = '']) => _print(value, prefix);

  void _printResponse(Object? value, [String prefix = '']) => _print(value, prefix);

  void _print(Object? object, String prefix) {
    if (!logEnabled) return;

    String content;
    if (object is Map || object is List) {
      content = _encoder.convert(object);
    } else {
      content = object.toString();
    }
    if (prefix.isNotEmpty) content = '$prefix: $content';
    developer.log(content);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final LocalStorageService(:accessToken, :languageCode) = localStorageService;

    if (accessToken?.isNotEmpty ?? false) {
      options.headers[io.HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
    }
    options.headers[io.HttpHeaders.acceptLanguageHeader] = languageCode ?? 'en';

    _printRequest('$_titleSeparator Request $_titleSeparator');
    _printRequest('[${options.method.toUpperCase()}] ${options.uri}');
    if (options.queryParameters.isNotEmpty) _printRequest(options.queryParameters, 'QueryParameters');
    _printRequest(options.headers, 'Headers');
    if (options.data is Map || options.data is Iterable || options.data is String) _printRequest(options.data, 'Data');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _printResponse('$_titleSeparator Response $_titleSeparator');
    _printResponse(
      '[${response.requestOptions.method.toUpperCase()}] [${response.statusCode}] ${response.requestOptions.uri}',
    );
    if (response.data is Map || response.data is List || response.data is String) _printResponse(response.data, 'Data');

    super.onResponse(response, handler);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    _printError('$_titleSeparator DioException $_titleSeparator');
    _printError('[${err.requestOptions.method.toUpperCase()}] [${err.response?.statusCode}] ${err.requestOptions.uri}');
    _printError('[${err.type}] ${err.message}');
    if (err.response?.data is Map || err.response?.data is String || err.response?.data is Iterable) {
      _printError(err.response?.data, 'Data');
    }

    if (err.response?.statusCode == 401) {
      final sessionToken = localStorageService.accessToken;
      final requestToken = err.requestOptions.headers[io.HttpHeaders.authorizationHeader]?.toString().split(' ').last;
      if (sessionToken == requestToken) {
        try {
          localStorageService.accessToken = await _refreshToken();
        } on DioException catch (error) {
          if (error.response?.statusCode case 401 || 409 || 404) {
            return super.onError(err.copyWith(error: const InvalidSessionException()), handler);
          }
        }
      }
    }

    super.onError(err, handler);
  }

  Future<String> _refreshToken() async {
    final headers = {
      io.HttpHeaders.authorizationHeader: 'Bearer ${localStorageService.accessToken}',
      io.HttpHeaders.acceptLanguageHeader: localStorageService.languageCode ?? 'en',
      io.HttpHeaders.contentTypeHeader: Headers.jsonContentType,
      io.HttpHeaders.acceptHeader: Headers.jsonContentType,
    };
    final response = await dioClient.put<Map<String, dynamic>>(
      '/auth/refresh-sessions',
      options: Options(headers: headers),
    );
    dynamic responseData = response.data;
    return responseData['data']['sessionToken'].toString();
  }
}
