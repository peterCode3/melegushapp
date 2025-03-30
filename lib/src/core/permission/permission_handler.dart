import 'dart:async';

import 'permission_status.dart';

abstract class PermissionHandler {
  const PermissionHandler();

  Future<bool> get hasPermission {
    return checkPermission().then((result) => result == PermissionResult.granted);
  }

  Future<bool> resolvePermission() async {
    final result = await requestPermission();
    switch (result) {
      case PermissionResult.denied:
        showPermissionDeniedAlert();
      case PermissionResult.granted:
        return true;
      case PermissionResult.permanentlyDenied:
        showPermissionPermanentlyDeniedAlert();
    }
    return false;
  }

  Future<PermissionResult> checkPermission();

  Future<ServiceResult> checkService();

  Future<PermissionResult> requestPermission();

  FutureOr<void> showPermissionDeniedAlert();

  FutureOr<void> showPermissionPermanentlyDeniedAlert();
}
