import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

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
    this.history = const [],
    this.photos = const [],
    this.documents = const [],
    this.title,
    this.isKey = false,
    this.isHybrid = false,
    required this.containerNo,
  });

  factory LogisticVehicleData.fromJson(Map<String, dynamic> json) => _$LogisticVehicleDataFromJson(json);

  final String manufacturer;
  final String model;
  final String vin;
  final VehicleCharacteristics? characteristics;
  final CustomerData? customer;
  final VehicleDestination? destination;
  final LogisticVehicleStatus? status;
  final List<LogisticVehicleStatus> history;
  final List<LogisticVehiclePhoto> photos;
  final List<LogisticDocumentData> documents;
  final LogisticVehicleTitle? title;
  final bool isKey;
  final bool isHybrid;
  final String? containerNo;

  @override
  List<Object?> get props => [
    id,
    manufacturer,
    model,
    vin,
    characteristics,
    customer,
    destination,
    status,
    history,
    photos,
    documents,
    title,
    isKey,
    isHybrid,
    containerNo,
  ];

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
final class LogisticVehiclePhoto extends BaseEntity {
  const LogisticVehiclePhoto({required super.id, required this.category, required this.file});

  final LogisticPhotoCategoryData category;
  final FileAttachment file;

  factory LogisticVehiclePhoto.fromJson(Map<String, dynamic> json) => _$LogisticVehiclePhotoFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticVehiclePhotoToJson(this);

  @override
  List<Object?> get props => [id, category, file];
}

@JsonSerializable()
final class LogisticVehicleTitle extends BaseEntity {
  const LogisticVehicleTitle({
    required super.id,
    required this.isTitle,
    required this.titleType,
    required this.titleReceivedDate,
    required this.titleNo,
    required this.titleState,
    required this.titleAmount,
  });

  factory LogisticVehicleTitle.fromJson(Map<String, dynamic> json) => _$LogisticVehicleTitleFromJson(json);

  final bool isTitle;
  final String titleType;
  @dateTimeFieldNullable
  final DateTime? titleReceivedDate;
  final String titleNo;
  final String titleState;
  final String titleAmount;

  @override
  List<Object?> get props => [id, isTitle, titleType, titleReceivedDate, titleNo, titleState, titleAmount];

  Map<String, dynamic> toJson() => _$LogisticVehicleTitleToJson(this);
}

@JsonSerializable()
final class LogisticDocumentData extends BaseEntity {
  const LogisticDocumentData({required super.id, required this.name, required this.file});

  final String name;
  final FileAttachment file;

  factory LogisticDocumentData.fromJson(Map<String, dynamic> json) => _$LogisticDocumentDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticDocumentDataToJson(this);

  @override
  List<Object?> get props => [id, name, file];
}
