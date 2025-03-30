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
