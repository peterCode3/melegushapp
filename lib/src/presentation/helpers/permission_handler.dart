import 'dart:async';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';

@immutable
abstract base class _PermissionHandlerImpl extends PermissionHandler {
  const _PermissionHandlerImpl(this.context);

  @protected
  final BuildContext context;

  FutureOr<PermissionHelper> _getPermissionHelper();

  FutureOr<String> _getPermissionName();

  @override
  Future<PermissionResult> checkPermission() async {
    final permissionHelper = await _getPermissionHelper();
    final result = await permissionHelper.checkPermission();
    return result;
  }

  @override
  Future<ServiceResult> checkService() async {
    final permissionHelper = await _getPermissionHelper();
    final result = await permissionHelper.checkService();
    return result;
  }

  @override
  Future<PermissionResult> requestPermission() async {
    final permissionHelper = await _getPermissionHelper();
    final result = await permissionHelper.requestPermission();
    return result;
  }

  @override
  Future<void> showPermissionDeniedAlert() async {
    final permissionName = await _getPermissionName();
    if (context.mounted) {
      showPermissionAlert(
        context: context,
        title: AppLocalizations.current.permissionDeniedModalTitle,
        content: AppLocalizations.current.permissionDeniedDescription(permissionName),
        onOpenSettings: () => AppSettings.openAppSettings(type: AppSettingsType.settings),
      );
    }
  }

  @override
  Future<void> showPermissionPermanentlyDeniedAlert() async {
    final permissionName = await _getPermissionName();
    if (context.mounted) {
      showPermissionAlert(
        context: context,
        title: AppLocalizations.current.permissionPermanentlyDeniedModalTitle,
        content: AppLocalizations.current.permissionPermanentlyDeniedDescription(permissionName),
        onOpenSettings: () => AppSettings.openAppSettings(type: AppSettingsType.settings),
      );
    }
  }
}

final class NotificationPermissionHandler extends _PermissionHandlerImpl {
  const NotificationPermissionHandler(super.context);

  @override
  FutureOr<PermissionHelper> _getPermissionHelper() => PermissionHelper.notification;

  @override
  FutureOr<String> _getPermissionName() => AppLocalizations.current.notificationPermissionName;

  @override
  Future<ServiceResult> checkService() {
    throw UnsupportedError('checkService() method is not supported!');
  }
}

final class PhotosPermissionHandler extends _PermissionHandlerImpl {
  const PhotosPermissionHandler(super.context);

  Future<bool> _requiresStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt < 33) return true;
    }
    return false;
  }

  @override
  Future<PermissionHelper> _getPermissionHelper() async {
    bool requiresStoragePermission = await _requiresStoragePermission();
    if (requiresStoragePermission) {
      return PermissionHelper.storage;
    }
    return PermissionHelper.photos;
  }

  @override
  Future<String> _getPermissionName() async {
    bool requiresStoragePermission = await _requiresStoragePermission();
    if (requiresStoragePermission) {
      return AppLocalizations.current.storagePermissionName;
    }
    return AppLocalizations.current.photosPermissionName;
  }

  @override
  Future<PermissionResult> checkPermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 33) return PermissionResult.granted;
    }
    return super.checkPermission();
  }

  @override
  Future<PermissionResult> requestPermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 33) return PermissionResult.granted;
    }
    return super.requestPermission();
  }

  @override
  Future<ServiceResult> checkService() {
    throw UnsupportedError('checkService() method is not supported!');
  }
}
