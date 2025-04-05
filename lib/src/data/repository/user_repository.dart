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

  Future<UserList> getUsers({int page = 1, int pageSize = 10, String? searchQuery}) async {
    final responseData = await _apiService.getUsersList(
      UserListRequest(page: page, pageSize: pageSize, search: searchQuery?.isEmpty ?? true ? null : searchQuery),
    );
    return responseData;
  }
}
