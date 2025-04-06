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

@JsonSerializable()
final class CreateUpdateGroupRequest extends Equatable {
  const CreateUpdateGroupRequest({required this.title, required this.name});

  factory CreateUpdateGroupRequest.fromJson(Map<String, dynamic> json) => _$CreateUpdateGroupRequestFromJson(json);

  final String title;
  final String name;

  @override
  List<Object?> get props => [title, name];

  Map<String, dynamic> toJson() => _$CreateUpdateGroupRequestToJson(this);
}

@JsonSerializable()
final class CreateUpdateUserRequest extends Equatable {
  const CreateUpdateUserRequest({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.phone,
    required this.groups,
    this.password,
    this.avatar,
    required this.isActive,
    required this.isSuperuser,
    required this.isStaff,
  });

  factory CreateUpdateUserRequest.fromJson(Map<String, dynamic> json) => _$CreateUpdateUserRequestFromJson(json);

  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String phone;
  final String? password;
  final int? avatar;
  final bool isActive;
  final bool isSuperuser;
  final bool isStaff;
  final List<int> groups;

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    username,
    email,
    phone,
    groups,
    password,
    avatar,
    isActive,
    isSuperuser,
    isStaff,
  ];

  Map<String, dynamic> toJson() => _$CreateUpdateUserRequestToJson(this);
}
