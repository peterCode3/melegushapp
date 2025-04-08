import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

part 'shipment_model.g.dart';

@JsonSerializable()
class ShipmentDataList extends Equatable {
  const ShipmentDataList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<ShipmentData> results;

  factory ShipmentDataList.fromJson(Map<String, dynamic> json) => _$ShipmentDataListFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentDataListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class ShipmentData extends BaseEntity {
  const ShipmentData({
    required super.id,
    required this.company,
    required this.shipmentType,
    required this.datetime,
    required this.completeDatetime,
    this.completed = false,
    required this.note,
    required this.vehicles,
  });

  final ShipmentCompanyData? company;
  final ShipmentTypeData shipmentType;
  final DateTime datetime;
  final DateTime? completeDatetime;
  final bool completed;
  final String? note;
  final List<dynamic>? vehicles;

  factory ShipmentData.fromJson(Map<String, dynamic> json) => _$ShipmentDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentDataToJson(this);

  @override
  List<Object?> get props => [id, company, shipmentType, datetime, completeDatetime, completed, note, vehicles];
}

@JsonSerializable()
class ShipmentFormData extends Equatable {
  const ShipmentFormData({required this.data, this.shipmentType = const [], this.company = const []});

  final ShipmentData? data;
  final List<ShipmentTypeData> shipmentType;
  final List<ShipmentCompanyData> company;

  factory ShipmentFormData.fromJson(Map<String, dynamic> json) => _$ShipmentFormDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentFormDataToJson(this);

  @override
  List<Object?> get props => [data, shipmentType, company];
}
