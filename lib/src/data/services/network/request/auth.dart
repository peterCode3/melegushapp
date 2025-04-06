import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth.g.dart';

@JsonSerializable()
final class LoginRequest extends Equatable {
  const LoginRequest({required this.username, required this.password});

  factory LoginRequest.fromJson(Map<String, dynamic> json) => _$LoginRequestFromJson(json);

  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];

  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}


@JsonSerializable()
final class ChangePasswordRequest extends Equatable {
  const ChangePasswordRequest({required this.oldPassword, required this.newPassword, required this.confirmPassword});

  factory ChangePasswordRequest.fromJson(Map<String, dynamic> json) => _$ChangePasswordRequestFromJson(json);

  final String oldPassword;
  final String newPassword;
  final String confirmPassword;

  @override
  List<Object?> get props => [oldPassword, newPassword, confirmPassword];

  Map<String, dynamic> toJson() => _$ChangePasswordRequestToJson(this);
}


@JsonSerializable()
final class UpdateUserRequest extends Equatable {
  const UpdateUserRequest({
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.phone,
    this.password,
    this.avatar,
    required this.isActive,
    required this.isSuperuser,
    required this.isStaff,
  });

  factory UpdateUserRequest.fromJson(Map<String, dynamic> json) => _$UpdateUserRequestFromJson(json);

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

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    username,
    email,
    phone,
    password,
    avatar,
    isActive,
    isSuperuser,
    isStaff,
  ];

  Map<String, dynamic> toJson() => _$UpdateUserRequestToJson(this);
}
