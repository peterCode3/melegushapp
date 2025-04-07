import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'shipment_type_model.g.dart';

@JsonSerializable()
class ShipmentTypeDataList extends Equatable {
  const ShipmentTypeDataList({required this.page, required this.results});

  final PageMetadata? page;
  final List<ShipmentTypeData>? results;

  factory ShipmentTypeDataList.fromJson(Map<String, dynamic> json) => _$ShipmentTypeDataListFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentTypeDataListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
class ShipmentTypeData extends Equatable {
  const ShipmentTypeData({
    required this.id,
    required this.name,
    required this.initialStatus,
    required this.completeStatus,
    required this.icon,
  });

  final int id;
  final LocalizedValue? name;

  @JsonKey(name: 'initial_status')
  final dynamic initialStatus;

  @JsonKey(name: 'complete_status')
  final dynamic completeStatus;
  final dynamic icon;

  factory ShipmentTypeData.fromJson(Map<String, dynamic> json) => _$ShipmentTypeDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentTypeDataToJson(this);

  @override
  List<Object?> get props => [id, name, initialStatus, completeStatus, icon];
}
