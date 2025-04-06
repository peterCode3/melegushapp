import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
final class UserListRequest extends Equatable {
  const UserListRequest({required this.page, required this.pageSize, this.search, this.status, this.groups, this.type});

  factory UserListRequest.fromJson(Map<String, dynamic> json) => _$UserListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;
  final String? status;
  final String? groups;
  final String? type;

  @override
  List<Object?> get props => [page, pageSize, search, status, groups, type];

  Map<String, dynamic> toJson() => _$UserListRequestToJson(this);
}

@JsonSerializable()
final class GroupListRequest extends Equatable {
  const GroupListRequest({required this.page, required this.pageSize, this.search});

  factory GroupListRequest.fromJson(Map<String, dynamic> json) => _$GroupListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize];

  Map<String, dynamic> toJson() => _$GroupListRequestToJson(this);
}
