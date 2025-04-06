import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import '../common/file_attachment_model.dart';
import '../common/page_metadata_model.dart';
import 'group_model.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserList extends Equatable {
  const UserList({required this.page, required this.results});

  factory UserList.fromJson(Map<String, dynamic> json) => _$UserListFromJson(json);

  final PageMetadata? page;
  final List<UserData>? results;

  @override
  List<Object?> get props => [page, results];

  Map<String, dynamic> toJson() => _$UserListToJson(this);
}

@JsonSerializable()
class UserData extends Equatable {
  const UserData({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.avatar,
    required this.isStaff,
    required this.isActive,
    required this.isSuperuser,
    this.groups = const [],
  });

  factory UserData.fromJson(Map<String, dynamic> json) => _$UserDataFromJson(json);

  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String phone;
  final FileAttachment? avatar;
  final bool isStaff;
  final bool isActive;
  final bool isSuperuser;
  final List<GroupData> groups;

  @override
  List<Object?> get props => [
    id,
    username,
    firstName,
    lastName,
    fullName,
    email,
    phone,
    avatar,
    isStaff,
    isActive,
    isSuperuser,
    groups,
  ];

  Map<String, dynamic> toJson() => _$UserDataToJson(this);
}

@JsonSerializable()
class UsersFilterData extends Equatable {
  const UsersFilterData({this.groups = const []});

  final List<GroupData> groups;

  factory UsersFilterData.fromJson(Map<String, dynamic> json) => _$UsersFilterDataFromJson(json);

  Map<String, dynamic> toJson() => _$UsersFilterDataToJson(this);

  @override
  List<Object?> get props => [groups];
}

@JsonSerializable()
class UsersFormData extends Equatable {
  const UsersFormData({this.groups = const []});

  final List<GroupData> groups;

  factory UsersFormData.fromJson(Map<String, dynamic> json) => _$UsersFormDataFromJson(json);

  Map<String, dynamic> toJson() => _$UsersFormDataToJson(this);

  @override
  List<Object?> get props => [groups];
}

@JsonEnum(valueField: 'value')
enum UserStatus {
  all(),
  active('active'),
  notActive('not-active');

  final String? value;

  const UserStatus([this.value]);
}

@JsonEnum(valueField: 'value')
enum UserType {
  staff('staff'),
  superuser('superuser');

  final String value;

  const UserType(this.value);
}
