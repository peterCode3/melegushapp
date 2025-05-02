import 'package:cross_file/cross_file.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/services/network/request/user.dart';

final class UserRepository extends BaseRepository {
  UserRepository({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<GroupList> getGroups({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getGroupList(
      GroupListRequest(page: page, pageSize: pageSize, search: searchQuery?.isEmpty ?? true ? null : searchQuery),
    );
    return responseData;
  }

  Future<GroupData> getGroupData(int id) async {
    final responseData = await _apiService.getGroupData(id);
    return responseData;
  }

  Future<UserList> getUsers({
    int page = 1,
    int pageSize = 10,
    String? searchQuery,
    UserStatus? status,
    Set<UserType>? types,
    Iterable<int>? groups,
  }) async {
    final responseData = await _apiService.getUsersList(
      UserListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
        status: status?.value ?? UserStatus.all.value,
        type: types?.isEmpty ?? true ? null : types?.map((e) => e.value).join(','),
        groups: groups?.isEmpty ?? true ? null : groups?.join(','),
      ),
    );
    return responseData;
  }

  Future<UserData> getUserData(int id) async {
    final responseData = await _apiService.getUserData(id);
    return responseData;
  }

  Future<UsersFilterData> getUsersFilter() async {
    final responseData = await _apiService.getUsersFilter();
    return responseData;
  }

  Future<UsersFormData> getUsersFormData(int? id) async {
    final responseData = await _apiService.getUsersFormData(id);
    return responseData;
  }

  Future<GroupData> createUpdateGroup({int? id, required String title, required String name}) async {
    final request = CreateUpdateGroupRequest(title: title, name: name);
    GroupData responseData;
    if (id == null) {
      responseData = await _apiService.createGroup(request);
    } else {
      responseData = await _apiService.updateGroup(id, request);
    }
    return responseData;
  }

  Future<UserData> createUpdateUser({
    required int? id,
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String phone,
    String? password,
    required bool isActive,
    required bool isSuperuser,
    required bool isStaff,
    int? avatarId,
    XFile? avatarFile,
    required List<int> groups,
  }) async {
    if (avatarFile != null) {
      final attachment = await _apiService.uploadFile('avatar', avatarFile);
      avatarId = attachment.id;
    }
    final request = CreateUpdateUserRequest(
      firstName: firstName,
      lastName: lastName,
      username: username,
      email: email,
      phone: phone,
      password: password,
      isActive: isActive,
      isSuperuser: isSuperuser,
      isStaff: isStaff,
      avatar: avatarId,
      groups: groups,
    );
    UserData responseData;
    if (id == null) {
      responseData = await _apiService.createUser(request);
    } else {
      responseData = await _apiService.updateUser(id, request);
    }
    return responseData;
  }

  Future<void> deleteUser(int id) async {
    await _apiService.deleteUser(id);
  }

  Future<void> deleteGroup(int id) async {
    await _apiService.deleteGroup(id);
  }
}
