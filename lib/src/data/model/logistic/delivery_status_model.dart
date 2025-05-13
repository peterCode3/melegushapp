import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'delivery_status_model.g.dart';

@JsonSerializable()
class LogisticDeliveryStatusList extends Equatable {
  const LogisticDeliveryStatusList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<LogisticDeliveryStatusData> results;

  factory LogisticDeliveryStatusList.fromJson(Map<String, dynamic> json) => _$LogisticDeliveryStatusListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticDeliveryStatusListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class LogisticDeliveryStatusData extends BaseEntity {
  const LogisticDeliveryStatusData({required super.id, required this.name, required this.icon, this.statusType});

  final LocalizedValue name;
  final FileAttachment? icon;
  final String? statusType;

  factory LogisticDeliveryStatusData.fromJson(Map<String, dynamic> json) => _$LogisticDeliveryStatusDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticDeliveryStatusDataToJson(this);

  @override
  List<Object?> get props => [id, name, icon, statusType];
}
