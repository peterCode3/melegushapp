import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

part 'shipment_type_model.g.dart';

@JsonSerializable()
class ShipmentTypeDataList extends Equatable {
  const ShipmentTypeDataList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<ShipmentTypeData> results;

  factory ShipmentTypeDataList.fromJson(Map<String, dynamic> json) => _$ShipmentTypeDataListFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentTypeDataListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class ShipmentTypeData extends BaseEntity {
  const ShipmentTypeData({
    required super.id,
    required this.name,
    required this.initialStatus,
    required this.completeStatus,
    required this.icon,
  });

  final LocalizedValue name;
  final int? initialStatus;
  final int? completeStatus;

  final FileAttachment? icon;

  factory ShipmentTypeData.fromJson(Map<String, dynamic> json) => _$ShipmentTypeDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentTypeDataToJson(this);

  @override
  List<Object?> get props => [id, name, initialStatus, completeStatus, icon];
}

@JsonSerializable()
class ShipmentTypeFormData extends Equatable {
  const ShipmentTypeFormData({required this.data, this.status = const []});

  final ShipmentTypeData? data;
  final List<StatusData> status;

  factory ShipmentTypeFormData.fromJson(Map<String, dynamic> json) => _$ShipmentTypeFormDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentTypeFormDataToJson(this);

  @override
  List<Object?> get props => [data, status];
}
