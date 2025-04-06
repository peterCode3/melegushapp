import 'package:equatable/equatable.dart';
import 'package:melegush/src/core/base/base_state.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class UsersState extends PaginationState<UserData> {
  const UsersState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filterData = const DataState(),
    this.filter = const UsersFilter(),
  });

  final DataState<UsersFilterData> filterData;
  final UsersFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filterData, filter]);

  @override
  UsersState copyWith({
    bool? loading,
    List<UserData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    DataState<UsersFilterData>? filterData,
    UsersFilter? filter,
  }) {
    return UsersState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      filterData: filterData ?? this.filterData,
      filter: filter ?? this.filter,
    );
  }
}

final class UsersFilter extends Equatable {
  const UsersFilter({this.status = UserStatus.all, this.types = const {}, this.groups = const {}});

  final UserStatus status;
  final Set<UserType> types;
  final Set<GroupData> groups;

  @override
  List<Object?> get props => [status, types, groups];
}
