import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';

part 'user_model.g.dart';

@JsonSerializable()
final class UserData extends BaseEntity {
  const UserData({
    required super.id,
    required this.username,
    this.firstName = '',
    this.lastName = '',
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.isStaff = false,
    this.isActive = true,
    this.isSuperuser = false,
    this.permissions = const [],
    this.avatar,
  });

  factory UserData.fromJson(Map<String, dynamic> json) => _$UserDataFromJson(json);

  final String username;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String phone;
  final bool isStaff;
  final bool isActive;
  final bool isSuperuser;
  final List<String> permissions;
  final UserAvatar? avatar;

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    fullName,
    email,
    phone,
    isStaff,
    isActive,
    isSuperuser,
    permissions,
    avatar,
  ];

  Map<String, dynamic> toJson() => _$UserDataToJson(this);

  UserData copyWith({
    String? username,
    String? firstName,
    String? lastName,
    String? fullName,
    String? email,
    String? phone,
    bool? isStaff,
    bool? isActive,
    bool? isSuperuser,
    List<String>? permissions,
    UserAvatar? avatar,
  }) {
    return UserData(
      id: id,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isStaff: isStaff ?? this.isStaff,
      isActive: isActive ?? this.isActive,
      isSuperuser: isSuperuser ?? this.isSuperuser,
      permissions: permissions ?? this.permissions,
      avatar: avatar ?? this.avatar,
    );
  }
}

@JsonSerializable()
final class UserAvatar extends BaseEntity {
  const UserAvatar({required super.id, required this.file, required this.name, required this.thumb});

  factory UserAvatar.fromJson(Map<String, dynamic> json) => _$UserAvatarFromJson(json);

  final String file;
  final String name;
  final String thumb;

  @override
  List<Object?> get props => [id, file, name, thumb];

  Map<String, dynamic> toJson() => _$UserAvatarToJson(this);
}
