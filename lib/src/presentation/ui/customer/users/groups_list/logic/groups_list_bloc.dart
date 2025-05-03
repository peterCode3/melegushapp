import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class GroupsListBloc extends PaginationListBloc<GroupData> {
  GroupsListBloc({required this.userRepository});

  @protected
  final UserRepository userRepository;

  @override
  Future<PaginationListResult<GroupData>> fetchData({required int page, required String searchQuery}) async {
    final response = await userRepository.getGroups(page: page, pageSize: 20, searchQuery: searchQuery);
    return PaginationListResult(results: response.results, page: response.page);
  }
}
