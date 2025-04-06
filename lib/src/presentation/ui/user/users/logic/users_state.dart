import 'package:equatable/equatable.dart';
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
    this.filter = const UsersFilter(),
  });

  final UsersFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  UsersState copyWith({
    bool? loading,
    List<UserData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    UsersFilter? filter,
  }) {
    return UsersState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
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
