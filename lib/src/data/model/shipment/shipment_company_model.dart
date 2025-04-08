import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

part 'shipment_company_model.g.dart';

@JsonSerializable()
class ShipmentCompanyDataList extends Equatable {
  const ShipmentCompanyDataList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<ShipmentCompanyData> results;

  factory ShipmentCompanyDataList.fromJson(Map<String, dynamic> json) => _$ShipmentCompanyDataListFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentCompanyDataListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class ShipmentCompanyData extends BaseEntity {
  const ShipmentCompanyData({required super.id, required this.name, this.shipmentType = const [], required this.icon});

  final String name;
  final List<int> shipmentType;
  final FileAttachment? icon;

  factory ShipmentCompanyData.fromJson(Map<String, dynamic> json) => _$ShipmentCompanyDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentCompanyDataToJson(this);

  @override
  List<Object?> get props => [id, name, shipmentType, icon];
}

@JsonSerializable()
class ShipmentCompanyFormData extends Equatable {
  const ShipmentCompanyFormData({this.data, required this.shipmentType});

  final ShipmentCompanyData? data;
  final List<ShipmentTypeData> shipmentType;

  factory ShipmentCompanyFormData.fromJson(Map<String, dynamic> json) => _$ShipmentCompanyFormDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentCompanyFormDataToJson(this);

  @override
  List<Object?> get props => [data, shipmentType];
}
