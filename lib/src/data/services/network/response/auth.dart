import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'auth.g.dart';

@JsonSerializable()
class AuthSuccessResponse extends Equatable {
  const AuthSuccessResponse({required this.access, required this.refresh, required this.user});

  factory AuthSuccessResponse.fromJson(Map<String, dynamic> json) => _$AuthSuccessResponseFromJson(json);

  final String access;
  final String refresh;
  final UserProfileData user;

  @override
  List<Object?> get props => [access, refresh, user];

  Map<String, dynamic> toJson() => _$AuthSuccessResponseToJson(this);
}
