import 'package:melegush/src/presentation/logic/user_profile.dart';

typedef UserPermissionChecker = bool Function(String permissionName);

extension UserPermissionExt on UserProfileBloc {
  UserPermissionChecker get permissionChecker {
    final profileData = state.data;

    if (profileData == null) return (permissionName) => false;
    if (profileData.isSuperuser) return (permissionName) => true;

    return (permissionName) {
      final permissionRegex = RegExp(permissionName, caseSensitive: false);
      return profileData.permissions.any(permissionRegex.hasMatch);
    };
  }
}
