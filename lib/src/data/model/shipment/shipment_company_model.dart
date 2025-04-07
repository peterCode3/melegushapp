import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'shipment_company_model.g.dart';

@JsonSerializable()
class ShipmentCompanyDataList extends Equatable {
  const ShipmentCompanyDataList({required this.page, required this.results});

  final PageMetadata? page;
  final List<ShipmentCompanyData>? results;

  factory ShipmentCompanyDataList.fromJson(Map<String, dynamic> json) => _$ShipmentCompanyDataListFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentCompanyDataListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
class ShipmentCompanyData extends Equatable {
  const ShipmentCompanyData({required this.id, required this.name, required this.shipmentType, required this.icon});

  final int id;
  final String name;

  @JsonKey(name: 'shipment_type')
  final List<int>? shipmentType;
  final dynamic icon;

  factory ShipmentCompanyData.fromJson(Map<String, dynamic> json) => _$ShipmentCompanyDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentCompanyDataToJson(this);

  @override
  List<Object?> get props => [id, name, shipmentType, icon];
}
