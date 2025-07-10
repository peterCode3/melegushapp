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
final class LogisticVehicleStatusList extends Equatable {
  const LogisticVehicleStatusList({this.vehicles = const []});

  factory LogisticVehicleStatusList.fromJson(Map<String, dynamic> json) => _$LogisticVehicleStatusListFromJson(json);

  final List<LogisticVehicleData> vehicles;

  @override
  List<Object?> get props => [vehicles];

  Map<String, dynamic> toJson() => _$LogisticVehicleStatusListToJson(this);
}

abstract base class BaseLogisticVehicleData extends BaseEntity {
  const BaseLogisticVehicleData({
    required super.id,
    required this.manufacturer,
    required this.model,
    required this.vin,
    required this.characteristics,
    this.documents = const [],
    this.title,
    this.isKey = false,
    this.isHybrid = false,
    required this.containerNo,
  });

  final String manufacturer;
  final String model;
  final String vin;
  final VehicleCharacteristics? characteristics;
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
    documents,
    title,
    isKey,
    isHybrid,
    containerNo,
  ];
}

@JsonSerializable()
final class LogisticVehicleData extends BaseLogisticVehicleData {
  const LogisticVehicleData({
    required super.id,
    required super.manufacturer,
    required super.model,
    required super.vin,
    required super.characteristics,
    required this.customer,
    required this.destination,
    required this.status,
    this.history = const [],
    this.photos = const [],
    super.documents = const [],
    super.title,
    super.isKey = false,
    super.isHybrid = false,
    required super.containerNo,
  });

  factory LogisticVehicleData.fromJson(Map<String, dynamic> json) => _$LogisticVehicleDataFromJson(json);

  final CustomerData? customer;
  final LogisticDestinationData? destination;
  final LogisticVehicleStatus? status;
  final List<LogisticVehicleHistory> history;
  final List<LogisticVehiclePhoto> photos;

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
final class LogisticVehicleHistory extends BaseEntity {
  const LogisticVehicleHistory({
    required super.id,
    required this.shipment,
    required this.vehicle,
    required this.status,
    required this.datetime,
    required this.exportDate,
    required this.eta,
    required this.loadingDate,
    required this.bookingNumber,
  });

  final int? shipment;
  final int? vehicle;
  final StatusData? status;
  @dateTimeFieldNullable
  final DateTime? datetime;
  @dateFieldNullable
  final DateTime? exportDate;
  @dateFieldNullable
  final DateTime? eta;
  @dateFieldNullable
  final DateTime? loadingDate;
  final String? bookingNumber;

  factory LogisticVehicleHistory.fromJson(Map<String, dynamic> json) => _$LogisticVehicleHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticVehicleHistoryToJson(this);

  @override
  List<Object?> get props => [id, shipment, vehicle, status, datetime, exportDate, eta, loadingDate, bookingNumber];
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
  final String? titleType;
  @dateFieldNullable
  final DateTime? titleReceivedDate;
  final String? titleNo;
  final String? titleState;
  final String? titleAmount;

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

@JsonSerializable()
class LogisticVehicleFormData extends Equatable {
  const LogisticVehicleFormData({
    required this.data,
    required this.destination,
    required this.status,
    required this.vehiclePhotoCategory,
    required this.customer,
    required this.titleType,
  });

  factory LogisticVehicleFormData.fromJson(Map<String, dynamic> json) => _$LogisticVehicleFormDataFromJson(json);

  @JsonKey(fromJson: _parseVehicleData)
  final PartialLogisticVehicleData? data;
  final List<LogisticDestinationData> destination;
  final List<StatusData> status;
  final List<LogisticPhotoCategoryData> vehiclePhotoCategory;
  final List<CustomerData> customer;
  final List<List<String>> titleType;

  @override
  List<Object?> get props => [data, destination, status, vehiclePhotoCategory, customer, titleType];

  Map<String, dynamic> toJson() => _$LogisticVehicleFormDataToJson(this);

  static PartialLogisticVehicleData? _parseVehicleData(Map<String, dynamic>? json) {
    if (json != null && json.containsKey('id')) {
      return PartialLogisticVehicleData.fromJson(json);
    }
    return null;
  }
}

@JsonSerializable()
final class PartialLogisticVehicleData extends BaseLogisticVehicleData {
  const PartialLogisticVehicleData({
    required super.id,
    required super.manufacturer,
    required super.model,
    required super.vin,
    required super.characteristics,
    required this.customer,
    required this.destination,
    required this.status,
    this.history = const [],
    this.photos = const [],
    super.documents = const [],
    super.title,
    super.isKey = false,
    super.isHybrid = false,
    required super.containerNo,
  });

  factory PartialLogisticVehicleData.fromJson(Map<String, dynamic> json) => _$PartialLogisticVehicleDataFromJson(json);

  final int? customer;
  final int? destination;
  final int? status;
  final List<PartialLogisticVehicleHistory> history;
  final List<PartialLogisticVehiclePhoto> photos;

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

  Map<String, dynamic> toJson() => _$PartialLogisticVehicleDataToJson(this);
}

@JsonSerializable()
final class PartialLogisticVehicleStatus extends BaseEntity {
  const PartialLogisticVehicleStatus({
    required super.id,
    required this.shipment,
    required this.vehicle,
    required this.status,
    required this.datetime,
  });

  final int? shipment;
  final int? vehicle;
  final int? status;
  @dateTimeFieldNullable
  final DateTime? datetime;

  factory PartialLogisticVehicleStatus.fromJson(Map<String, dynamic> json) =>
      _$PartialLogisticVehicleStatusFromJson(json);

  Map<String, dynamic> toJson() => _$PartialLogisticVehicleStatusToJson(this);

  @override
  List<Object?> get props => [id, shipment, vehicle, status, datetime];
}

@JsonSerializable()
final class PartialLogisticVehicleHistory extends BaseEntity {
  const PartialLogisticVehicleHistory({
    required super.id,
    required this.shipment,
    required this.vehicle,
    required this.status,
    required this.datetime,
    required this.exportDate,
    required this.eta,
    required this.loadingDate,
    required this.bookingNumber,
  });

  final int? shipment;
  final int? vehicle;
  final int? status;
  @dateTimeFieldNullable
  final DateTime? datetime;
  @dateFieldNullable
  final DateTime? exportDate;
  @dateFieldNullable
  final DateTime? eta;
  @dateFieldNullable
  final DateTime? loadingDate;
  final String? bookingNumber;

  factory PartialLogisticVehicleHistory.fromJson(Map<String, dynamic> json) =>
      _$PartialLogisticVehicleHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$PartialLogisticVehicleHistoryToJson(this);

  @override
  List<Object?> get props => [
    id,
    shipment,
    vehicle,
    status,
    datetime,
    exportDate,
    eta,
    loadingDate,
    bookingNumber,
  ];
}

@JsonSerializable()
final class PartialLogisticVehiclePhoto extends BaseEntity {
  const PartialLogisticVehiclePhoto({required super.id, required this.category, required this.file});

  final int category;
  final FileAttachment file;

  factory PartialLogisticVehiclePhoto.fromJson(Map<String, dynamic> json) =>
      _$PartialLogisticVehiclePhotoFromJson(json);

  Map<String, dynamic> toJson() => _$PartialLogisticVehiclePhotoToJson(this);

  @override
  List<Object?> get props => [id, category, file];
}

@JsonSerializable()
final class PartialLogisticVehicleTitle extends Equatable {
  const PartialLogisticVehicleTitle({
    required this.id,
    required this.isTitle,
    required this.titleType,
    required this.titleReceivedDate,
    required this.titleNo,
    required this.titleState,
    required this.titleAmount,
  });

  factory PartialLogisticVehicleTitle.fromJson(Map<String, dynamic> json) =>
      _$PartialLogisticVehicleTitleFromJson(json);

  final int? id;
  final bool isTitle;
  final String? titleType;
  @dateFieldNullable
  final DateTime? titleReceivedDate;
  final String? titleNo;
  final String? titleState;
  final String? titleAmount;

  @override
  List<Object?> get props => [id, isTitle, titleType, titleReceivedDate, titleNo, titleState, titleAmount];

  Map<String, dynamic> toJson() => _$PartialLogisticVehicleTitleToJson(this);
}

@JsonSerializable()
class LogisticVehicleFilterData extends Equatable {
  const LogisticVehicleFilterData({this.destination = const [], this.status = const [], this.customer = const []});

  final List<LogisticDestinationData> destination;
  final List<StatusData> status;
  final List<CustomerData> customer;

  factory LogisticVehicleFilterData.fromJson(Map<String, dynamic> json) => _$LogisticVehicleFilterDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticVehicleFilterDataToJson(this);

  @override
  List<Object?> get props => [destination, status, customer];
}

@JsonSerializable()
class LogisticVehicleStatusCount extends Equatable {
  const LogisticVehicleStatusCount({
    this.initial,
    this.onHand,
    this.manifest,
    this.onTheWay,
    this.shipped,
    this.pickedUp,
    this.arrived,
    this.handedOver,
    this.complete,
  });

  final ({int count})? initial;
  final ({int count})? onHand;
  final ({int count})? manifest;
  final ({int count})? onTheWay;
  final ({int count})? shipped;
  final ({int count})? pickedUp;
  final ({int count})? arrived;
  final ({int count})? handedOver;
  final ({int count})? complete;

  @override
  List<Object?> get props => [initial, onHand, manifest, onTheWay, shipped, pickedUp, arrived, handedOver, complete];

  factory LogisticVehicleStatusCount.fromJson(Map<String, dynamic> json) => _$LogisticVehicleStatusCountFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticVehicleStatusCountToJson(this);
}
