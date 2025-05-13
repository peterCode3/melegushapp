
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';

import 'common/file_attachment_model.dart';
import 'common/localization_model.dart';

part 'status_model.g.dart';

@JsonSerializable()
final class StatusData extends BaseEntity {
  const StatusData({required super.id, required this.name, required this.icon, this.statusType});

  factory StatusData.fromJson(Map<String, dynamic> json) => _$StatusDataFromJson(json);

  final LocalizedValue name;
  final FileAttachment? icon;
  final String? statusType;

  Map<String, dynamic> toJson() => _$StatusDataToJson(this);

  @override
  List<Object?> get props => [id, name, icon, statusType];
}
