import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';

import '../common/file_attachment_model.dart';
import '../common/localization_model.dart';
import '../common/page_metadata_model.dart';
import '../customer_model.dart';

part 'vehicle_model.g.dart';

@JsonSerializable()
final class LogisticVehicleList extends Equatable {
  const LogisticVehicleList({required this.page, this.results = const []});

  factory LogisticVehicleList.fromJson(Map<String, dynamic> json) => _$LogisticVehicleListFromJson(json);

  final PageMetadata page;
  final List<LogisticVehicleData> results;

  @override
  List<Object?> get props => [page, results];

  Map<String, dynamic> toJson() => _$LogisticVehicleListToJson(this);
}

@JsonSerializable()
final class LogisticVehicleData extends BaseEntity {
  const LogisticVehicleData({
    required super.id,
    required this.manufacturer,
    required this.model,
    required this.vin,
    required this.characteristics,
    required this.customer,
    required this.destination,
    required this.status,
  });

  factory LogisticVehicleData.fromJson(Map<String, dynamic> json) => _$LogisticVehicleDataFromJson(json);

  final String manufacturer;
  final String model;
  final String vin;
  final VehicleCharacteristics? characteristics;
  final CustomerData? customer;
  final VehicleDestination? destination;
  final LogisticVehicleStatus? status;

  @override
  List<Object?> get props => [id, manufacturer, model, vin, characteristics, customer, destination, status];

  Map<String, dynamic> toJson() => _$LogisticVehicleDataToJson(this);
}

@JsonSerializable()
class VehicleCharacteristics extends Equatable {
  const VehicleCharacteristics({required this.year, required this.color, required this.lotId, required this.buyerId});

  factory VehicleCharacteristics.fromJson(Map<String, dynamic> json) => _$VehicleCharacteristicsFromJson(json);

  final String year;
  final String color;
  final String? lotId;
  final String? buyerId;

  @override
  List<Object?> get props => [year, color, lotId, buyerId];

  Map<String, dynamic> toJson() => _$VehicleCharacteristicsToJson(this);
}

@JsonSerializable()
final class VehicleDestination extends BaseEntity {
  const VehicleDestination({required super.id, required this.country, required this.city, required this.icon});

  factory VehicleDestination.fromJson(Map<String, dynamic> json) => _$VehicleDestinationFromJson(json);

  final LocalizedValue country;
  final LocalizedValue city;
  final FileAttachment? icon;

  @override
  List<Object?> get props => [id, country, city, icon];

  Map<String, dynamic> toJson() => _$VehicleDestinationToJson(this);
}

@JsonSerializable()
final class LogisticVehicleStatus extends BaseEntity {
  const LogisticVehicleStatus({
    required super.id,
    required this.shipment,
    required this.vehicle,
    required this.status,
    required this.datetime,
  });

  final int? shipment;
  final int? vehicle;
  final StatusData? status;
  @dateTimeFieldNullable
  final DateTime? datetime;

  factory LogisticVehicleStatus.fromJson(Map<String, dynamic> json) => _$LogisticVehicleStatusFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticVehicleStatusToJson(this);

  @override
  List<Object?> get props => [id, shipment, vehicle, status, datetime];
}

@JsonSerializable()
final class StatusData extends BaseEntity {
  const StatusData({required super.id, required this.name, required this.icon});

  factory StatusData.fromJson(Map<String, dynamic> json) => _$StatusDataFromJson(json);

  final LocalizedValue name;
  final FileAttachment? icon;

  Map<String, dynamic> toJson() => _$StatusDataToJson(this);

  @override
  List<Object?> get props => [id, name, icon];
}
