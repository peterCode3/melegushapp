import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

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
