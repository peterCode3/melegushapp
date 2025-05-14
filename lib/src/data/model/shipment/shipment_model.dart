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
class CustomerShipmentDataList extends Equatable {
  const CustomerShipmentDataList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<CustomerShipmentData> results;

  factory CustomerShipmentDataList.fromJson(Map<String, dynamic> json) => _$CustomerShipmentDataListFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerShipmentDataListToJson(this);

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
    this.vehicles = const [],
    this.documents = const [],
  });

  final ShipmentCompanyData? company;
  final ShipmentTypeData shipmentType;
  final DateTime datetime;
  final DateTime? completeDatetime;
  final bool completed;
  final String? note;
  final List<ShipmentVehicleData> vehicles;
  final List<ShipmentDocumentData> documents;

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
    note,
    vehicles,
    documents,
  ];
}

@JsonSerializable()
final class CustomerShipmentData extends BaseEntity {
  const CustomerShipmentData({
    required super.id,
    required this.company,
    required this.shipmentType,
    required this.datetime,
    required this.completeDatetime,
    this.completed = false,
    required this.note,
  });

  final ShipmentCompanyData? company;
  final ShipmentTypeData shipmentType;
  final DateTime datetime;
  final DateTime? completeDatetime;
  final bool completed;
  final String? note;

  factory CustomerShipmentData.fromJson(Map<String, dynamic> json) => _$CustomerShipmentDataFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerShipmentDataToJson(this);

  @override
  List<Object?> get props =>
      [
        id,
        company,
        shipmentType,
        datetime,
        completeDatetime,
        completed,
        note,
      ];
}

@JsonSerializable()
final class PartialShipmentData extends BaseEntity {
  const PartialShipmentData({
    required super.id,
    required this.company,
    required this.shipmentType,
    required this.datetime,
    required this.completeDatetime,
    this.completed = false,
    required this.note,
    this.vehicles = const [],
    this.documents = const [],
  });

  final int? company;
  final int shipmentType;
  final DateTime datetime;
  final DateTime? completeDatetime;
  final bool completed;
  final String? note;
  final List<ShipmentVehicleData> vehicles;
  final List<ShipmentDocumentData> documents;

  factory PartialShipmentData.fromJson(Map<String, dynamic> json) => _$PartialShipmentDataFromJson(json);

  Map<String, dynamic> toJson() => _$PartialShipmentDataToJson(this);

  @override
  List<Object?> get props => [
    id,
    company,
    shipmentType,
    datetime,
    completeDatetime,
    completed,
    note,
    vehicles,
    documents,
  ];
}

@JsonSerializable()
final class ShipmentVehicleData extends BaseEntity {
  const ShipmentVehicleData({required super.id, required this.vehicle});

  factory ShipmentVehicleData.fromJson(Map<String, dynamic> json) => _$ShipmentVehicleDataFromJson(json);

  final LogisticVehicleData vehicle;

  @override
  List<Object?> get props => [vehicle];

  Map<String, dynamic> toJson() => _$ShipmentVehicleDataToJson(this);
}

@JsonSerializable()
final class ShipmentDocumentData extends BaseEntity {
  const ShipmentDocumentData({required super.id, required this.name, required this.file});

  factory ShipmentDocumentData.fromJson(Map<String, dynamic> json) => _$ShipmentDocumentDataFromJson(json);

  final String name;
  final FileAttachment? file;

  @override
  List<Object?> get props => [id, name, file];

  Map<String, dynamic> toJson() => _$ShipmentDocumentDataToJson(this);
}

@JsonSerializable()
class ShipmentFormData extends Equatable {
  const ShipmentFormData({required this.data, this.shipmentType = const [], this.company = const []});

  final PartialShipmentData? data;
  final List<ShipmentTypeData> shipmentType;
  final List<ShipmentCompanyData> company;

  factory ShipmentFormData.fromJson(Map<String, dynamic> json) => _$ShipmentFormDataFromJson(json);

  Map<String, dynamic> toJson() => _$ShipmentFormDataToJson(this);

  @override
  List<Object?> get props => [data, shipmentType, company];
}
