import 'package:flutter/foundation.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class UsersListBloc extends PaginationListBloc<UserData> {
  UsersListBloc({required this.userRepository});

  @protected
  final UserRepository userRepository;

  @override
  Future<PaginationListResult<UserData>> fetchData({required int page, required String searchQuery}) async {
    final response = await userRepository.getUsers(page: state.currentPage, searchQuery: state.searchQuery);
    return PaginationListResult(page: response.page, results: response.results);
  }
}
