import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'delivery_status_model.g.dart';

@JsonSerializable()
class LogisticDeliveryStatusList extends Equatable {
  const LogisticDeliveryStatusList({required this.page, required this.results});

  final PageMetadata? page;
  final List<LogisticDeliveryDestinationData>? results;

  factory LogisticDeliveryStatusList.fromJson(Map<String, dynamic> json) =>
      _$LogisticDeliveryStatusListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticDeliveryStatusListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class LogisticDeliveryDestinationData extends BaseEntity {
  const LogisticDeliveryDestinationData({required super.id, required this.name, required this.icon});

  final LocalizedValue? name;
  final FileAttachment? icon;

  factory LogisticDeliveryDestinationData.fromJson(Map<String, dynamic> json) => _$LogisticDeliveryDestinationDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticDeliveryDestinationDataToJson(this);

  @override
  List<Object?> get props => [id, name, icon];
}
