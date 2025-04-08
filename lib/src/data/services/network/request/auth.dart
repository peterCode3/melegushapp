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

@JsonSerializable(includeIfNull: true)
final class UpdateProfileRequest extends Equatable {
  const UpdateProfileRequest({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.username,
    required this.email,
    required this.phone,
    this.avatar,
  });

  factory UpdateProfileRequest.fromJson(Map<String, dynamic> json) => _$UpdateProfileRequestFromJson(json);

  final int id;
  final String firstName;
  final String lastName;
  final String fullName;
  final String username;
  final String email;
  final String phone;
  final int? avatar;

  @override
  List<Object?> get props => [id, firstName, lastName, fullName, username, email, phone, avatar];

  Map<String, dynamic> toJson() => _$UpdateProfileRequestToJson(this);
}
