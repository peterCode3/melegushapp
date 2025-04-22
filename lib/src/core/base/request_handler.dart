import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/core/core.dart';

typedef RequestCallback<T> = FutureOr<T> Function();
typedef ErrorHandlerCallback = void Function(Object error, StackTrace? stackTrace);
typedef LoadingHandlerCallback = void Function(bool loading);

abstract mixin class RequestHandler {
  void handleError(Object error, StackTrace? stackTrace);

  @protected
  Future<T?> processRequest<T>(
    RequestCallback<T> request, {
    LoadingHandlerCallback? loadingHandler,
    ErrorHandlerCallback? errorHandler,
    bool throwOnError = false,
  }) async {
    T? result;
    try {
      loadingHandler?.call(true);
      result = await request();
    } catch (error, stackTrace) {
      if (throwOnError) {
        if (error is DioException && error.error is SessionExpiredException) handleError(error, null);
        rethrow;
      }

      if (errorHandler != null) {
        if (error is DioException && error.error is SessionExpiredException) handleError(error, null);
        errorHandler.call(error, stackTrace);
      } else {
        handleError(error, stackTrace);
      }
    } finally {
      loadingHandler?.call(false);
    }
    return result;
  }
}
