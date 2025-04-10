import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io' as io;

import 'package:dio/dio.dart';
import 'package:melegush/src/core/core.dart';

import '../local_storage_service.dart';

class ApiInterceptor extends Interceptor {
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

    final exception = _transformError(err);

    super.onError(err.copyWith(error: exception), handler);
  }

  Object? _transformError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout || DioExceptionType.receiveTimeout || DioExceptionType.sendTimeout:
        return const RequestTimeoutException();

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;

        if (statusCode != null) {
          switch (statusCode) {
            case 401:
              return const SessionExpiredException();

            case >= 400 && <= 499:
              final responseData = error.response?.data;
              if (responseData is Map<String, dynamic>) {
                final nonFieldErrors = responseData['non_field_errors'];
                if (nonFieldErrors is Iterable && nonFieldErrors.isNotEmpty) {
                  final message = nonFieldErrors.first['message'].toString();
                  return InvalidResponseException(message: message, statusCode: statusCode);
                }

                final Map<String, String> errors = {};
                responseData.forEach((key, value) {
                  if (value is Iterable && value.isNotEmpty) {
                    errors[key] = nonFieldErrors.first['message'].toString();
                  }
                });

                return InvalidResponseException(statusCode: statusCode, message: null, errors: errors);
              }
            case >= 500 && <= 599:
              return const InternalServerException();
          }
        }
        break;

      case DioExceptionType.cancel:
        return const RequestCancelledException();

      case DioExceptionType.connectionError:
        return const NetworkConnectionException();

      case DioExceptionType.badCertificate:
        break;
      case DioExceptionType.unknown:
        if (error.error is io.HttpException || error.error is io.SocketException) {
          return const NetworkConnectionException();
        }
        break;
    }
    return error.error;
  }
}
