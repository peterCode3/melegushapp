import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/destination_model.dart';
import 'package:melegush/src/utils/log.dart';

import 'network/request/auth.dart';
import 'network/request/logistic.dart';
import 'network/request/user.dart';
import 'network/response/auth.dart';

List<T> _parseList<T>(dynamic value, T Function(Map<String, dynamic> json) parser) {
  if (value is String && value.isNotEmpty) {
    try {
      value = jsonDecode(value);
    } catch (error) {
      Log.error('_parseList => $error');
    }
  }
  if (value is! Iterable) return [];

  final List<T> list = <T>[];
  for (final element in value) {
    try {
      list.add(parser(element as Map<String, dynamic>));
    } catch (error, stackTrace) {
      Log.error('_parseList => $error');
      Log.error('_parseList => $stackTrace');
    }
  }
  return list;
}

class ApiService {
  ApiService(this._dioClient);

  final Dio _dioClient;

  FutureOr<T> _parseResponseData<T>(Response<dynamic> response, T Function(dynamic responseData) parser) {
    return compute((message) {
      try {
        return parser(message);
      } catch (error, stackTrace) {
        Log.error(error);
        Log.error(stackTrace);
      }
      return parser(message);
    }, response.data);
  }

  //region ---------------------------------------- Auth ----------------------------------------

  Future<AuthSuccessResponse> userLogin(LoginRequest request) async {
    final response = await _dioClient.post<dynamic>('/v1/user/login/', data: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => AuthSuccessResponse.fromJson(responseData as Map<String, dynamic>),
    );
  }

  //endregion ---------------------------------------- Auth ----------------------------------------

  //region ---------------------------------------- User ----------------------------------------
  Future<UserData> getUserProfile() async {
    final response = await _dioClient.get<dynamic>('/v1/user/account/');
    return _parseResponseData(
      response,
      (responseData) => UserData.fromJson(responseData['user'] as Map<String, dynamic>),
    );
  }

  Future<void> changePassword(ChangePasswordRequest request) async {
    await _dioClient.post<dynamic>('/v1/user/user/change-password/', data: request.toJson());
  }

  Future<DashboardData> getDashboardData() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/dashboard/');
    return _parseResponseData(response, (responseData) => DashboardData.fromJson(responseData as Map<String, dynamic>));
  }

  //endregion ---------------------------------------- User ----------------------------------------

  //region ---------------------------------------- Dashboard ----------------------------------------
  Future<DashboardData> getDashboard() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/dashboard');
    return _parseResponseData(response, (responseData) => DashboardData.fromJson(responseData as Map<String, dynamic>));
  }

  //endregion ---------------------------------------- Dashboard ----------------------------------------

  //region ---------------------------------------- Logistic ----------------------------------------
  Future<LogisticVehicleList> getLogisticVehicles(LogisticVehicleListRequest request) async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle/', queryParameters: request.toJson());
    return _parseResponseData(
      response,
      (responseData) => LogisticVehicleList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  Future<LogisticDestinationList> getLogisticDestination() async {
    final response = await _dioClient.get<dynamic>('/v1/logistic/vehicle/?page=1&page_size=10');
    return _parseResponseData(
      response,
      (responseData) => LogisticDestinationList.fromJson(responseData as Map<String, dynamic>),
    );
  }

  //endregion ---------------------------------------- Logistic ----------------------------------------
}
