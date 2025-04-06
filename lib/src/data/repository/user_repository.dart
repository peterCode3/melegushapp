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
    required UserStatus status,
    required Set<UserType> types,
    required Iterable<int> groups,
  }) async {
    final responseData = await _apiService.getUsersList(
      UserListRequest(
        page: page,
        pageSize: pageSize,
        search: searchQuery?.isEmpty ?? true ? null : searchQuery,
        status: status.value,
        type: types.isEmpty ? null : types.map((e) => e.value).join(','),
        groups: groups.isEmpty ? null : groups.join(','),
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

  Future<GroupData> createGroup({required String title, required String name}) async {
    final responseData = await _apiService.createGroup(CreateUpdateGroupRequest(title: title, name: name));
    return responseData;
  }

  Future<GroupData> updateGroup({required int id, required String title, required String name}) async {
    final responseData = await _apiService.updateGroup(id, CreateUpdateGroupRequest(title: title, name: name));
    return responseData;
  }
}
