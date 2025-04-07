import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'shipment_model.g.dart';

@JsonSerializable()
class ShipmentDataList extends Equatable {
  const ShipmentDataList({required this.page, required this.results});

  final PageMetadata page;
  final List<ShipmentData>? results;

  factory ShipmentDataList.fromJson(Map<String, dynamic> json) => _$ShipmentDataListFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentDataListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
class ShipmentData extends Equatable {
  const ShipmentData({
    required this.id,
    required this.company,
    required this.shipmentType,
    required this.datetime,
    required this.completeDatetime,
    required this.completed,
    required this.extraData,
    required this.note,
    required this.vehicles,
  });

  final int id;
  final Company? company;

  @JsonKey(name: 'shipment_type')
  final ShipmentType? shipmentType;
  final DateTime? datetime;

  @JsonKey(name: 'complete_datetime')
  final DateTime? completeDatetime;
  final bool completed;

  @JsonKey(name: 'extra_data')
  final dynamic extraData;
  final String? note;
  final List<dynamic>? vehicles;

  factory ShipmentData.fromJson(Map<String, dynamic> json) => _$ShipmentDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentDataToJson(this);

  @override
  List<Object?> get props => [
    id,
    company,
    shipmentType,
    datetime,
    completeDatetime,
    completed,
    extraData,
    note,
    vehicles,
  ];
}

@JsonSerializable()
class Company extends Equatable {
  const Company({required this.id, required this.name, required this.icon});

  final int id;
  final String name;
  final dynamic icon;

  factory Company.fromJson(Map<String, dynamic> json) => _$CompanyFromJson(json);

  Map<String, dynamic> toJson() => _$CompanyToJson(this);

  @override
  List<Object?> get props => [id, name, icon];
}

@JsonSerializable()
class ShipmentType extends Equatable {
  const ShipmentType({required this.id, required this.name, required this.icon});

  final int id;
  final LocalizedValue? name;
  final dynamic icon;

  factory ShipmentType.fromJson(Map<String, dynamic> json) => _$ShipmentTypeFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentTypeToJson(this);

  @override
  List<Object?> get props => [id, name, icon];
}
