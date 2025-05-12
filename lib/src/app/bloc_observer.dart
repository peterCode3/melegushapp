import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';

class AppBlocObserver extends BlocObserver {
  AppBlocObserver(this.navigatorKey);

  final GlobalKey<NavigatorState> navigatorKey;
  bool logEnabled = true;

  void _log(String value) {
    if (kDebugMode && logEnabled) {
      developer.log(value);
    }
  }

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    _log('onCreate: ${bloc.runtimeType} { state: ${bloc.state} }');
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    _log('onEvent: ${bloc.runtimeType} { event: $event }');
  }

  @override
  void onTransition(Bloc<dynamic, dynamic> bloc, Transition<dynamic, dynamic> transition) {
    super.onTransition(bloc, transition);
    _log(
      'onTransition: ${bloc.runtimeType} { event: ${transition.event}, currentState: ${transition.currentState}, nextState: ${transition.nextState} }',
    );
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    _log('onChange: ${bloc.runtimeType} { currentState: ${change.currentState}, nextState: ${change.nextState} }');
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    _log('onClose: ${bloc.runtimeType}');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    _log('onError: ${bloc.runtimeType} { error: $error, stackTrace:$stackTrace }');

    if (error is BaseException) {
      _handleExceptions(error);
    } else if (error is DioException) {
      if (error.error != null && error.error is BaseException) {
        _handleExceptions(error.error as BaseException);
      } else {
        _handleExceptions(const RequestFailedException());
      }
    }
  }

  void _handleExceptions(BaseException error) {
    // Show errors with overlay context
    final context = navigatorKey.currentContext;
    final localizations = context?.localizations;
    _log('_handleExceptions: ${error.runtimeType}');

    if (localizations == null) return;

    final overlayContext = navigatorKey.currentState?.overlay?.context;
    assert(overlayContext != null, 'Navigator key is not assigned with any `Navigator` widget!');

    // Check that context contains material widget to properly show error widgets.
    debugCheckHasMaterialLocalizations(overlayContext!);

    switch (error) {
      case NetworkConnectionException():
        showErrorMessage(context: overlayContext, content: localizations.internetErrorMessage);
        break;
      case InternalServerException():
        showErrorMessage(context: overlayContext, content: localizations.serverErrorMessage);
        break;
      case RequestTimeoutException():
        showErrorMessage(context: overlayContext, content: localizations.timeoutErrorMessage);
        break;
      case SessionExpiredException():
        context?.read<UserProfileBloc>().add(const UserLoggedOut());
        break;
      case InvalidResponseException(message: String? message, errors: Map<String, dynamic>? errors):
        if (message != null && message.isNotEmpty) {
          showErrorMessage(context: overlayContext, content: message);
        } else if (errors != null && errors.isNotEmpty) {
          String error = errors.entries.fold('', (previousValue, element) => '$previousValue${element.value}\n').trim();
          showErrorMessage(context: overlayContext, content: error);
        } else {
          showErrorMessage(context: overlayContext, content: localizations.unknownErrorMessage);
        }
        break;
      case RequestFailedException():
        showErrorMessage(context: overlayContext, content: localizations.unknownErrorMessage);
        break;
      case RequestCancelledException():
        break;
      case RequestProcessingException():
        showErrorMessage(context: overlayContext, content: error.message);
    }
  }
}
