import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'logistic.g.dart';

@JsonSerializable()
final class LogisticVehicleListRequest extends Equatable {
  const LogisticVehicleListRequest({
    required this.page,
    required this.pageSize,
    this.search,
    this.status,
    this.customer,
    this.destination,
  });

  factory LogisticVehicleListRequest.fromJson(Map<String, dynamic> json) => _$LogisticVehicleListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;
  final int? status;
  final int? customer;
  final int? destination;

  @override
  List<Object?> get props => [page, pageSize, search, status, customer, destination];

  Map<String, dynamic> toJson() => _$LogisticVehicleListRequestToJson(this);
}

@JsonSerializable()
final class LogisticDestinationListRequest extends Equatable {
  const LogisticDestinationListRequest({required this.page, required this.pageSize, this.search});

  factory LogisticDestinationListRequest.fromJson(Map<String, dynamic> json) =>
      _$LogisticDestinationListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search];

  Map<String, dynamic> toJson() => _$LogisticDestinationListRequestToJson(this);
}

@JsonSerializable()
final class LogisticDeliveryStatusListRequest extends Equatable {
  const LogisticDeliveryStatusListRequest({required this.page, required this.pageSize, this.search});

  factory LogisticDeliveryStatusListRequest.fromJson(Map<String, dynamic> json) =>
      _$LogisticDeliveryStatusListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search];

  Map<String, dynamic> toJson() => _$LogisticDeliveryStatusListRequestToJson(this);
}

@JsonSerializable()
final class LogisticPhotoCategoryListRequest extends Equatable {
  const LogisticPhotoCategoryListRequest({required this.page, required this.pageSize, this.search});

  factory LogisticPhotoCategoryListRequest.fromJson(Map<String, dynamic> json) =>
      _$LogisticPhotoCategoryListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search];

  Map<String, dynamic> toJson() => _$LogisticPhotoCategoryListRequestToJson(this);
}

@JsonSerializable()
final class LogisticInvoiceListRequest extends Equatable {
  const LogisticInvoiceListRequest({required this.page, required this.pageSize, this.search});

  factory LogisticInvoiceListRequest.fromJson(Map<String, dynamic> json) => _$LogisticInvoiceListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;

  @override
  List<Object?> get props => [page, pageSize, search];

  Map<String, dynamic> toJson() => _$LogisticInvoiceListRequestToJson(this);
}

@JsonSerializable()
final class LogisticCustomerInvoiceListRequest extends Equatable {
  const LogisticCustomerInvoiceListRequest({required this.page, required this.pageSize, this.search, this.type});

  factory LogisticCustomerInvoiceListRequest.fromJson(Map<String, dynamic> json) =>
      _$LogisticCustomerInvoiceListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;
  final String? type;

  @override
  List<Object?> get props => [page, pageSize, search, type];

  Map<String, dynamic> toJson() => _$LogisticCustomerInvoiceListRequestToJson(this);
}

@JsonSerializable(includeIfNull: true)
final class CreateUpdateLogisticCustomerInvoiceRequest extends Equatable {
  const CreateUpdateLogisticCustomerInvoiceRequest({
    this.id,
    required this.type,
    required this.file,
    required this.date,
  });

  factory CreateUpdateLogisticCustomerInvoiceRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateLogisticCustomerInvoiceRequestFromJson(json);

  final int? id;
  final int type;
  final int file;
  final String date;

  @override
  List<Object?> get props => [id, type, file, date];

  Map<String, dynamic> toJson() => _$CreateUpdateLogisticCustomerInvoiceRequestToJson(this);
}

@JsonSerializable(includeIfNull: true)
final class CreateLogisticInvoiceRequest extends Equatable {
  const CreateLogisticInvoiceRequest({required this.name, required this.template, required this.datetime});

  factory CreateLogisticInvoiceRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateLogisticInvoiceRequestFromJson(json);

  final String name;
  final String template;
  final String datetime;

  @override
  List<Object?> get props => [name, template, datetime];

  Map<String, dynamic> toJson() => _$CreateLogisticInvoiceRequestToJson(this);
}

@JsonSerializable(includeIfNull: true)
final class CreateUpdateLogisticPhotoCategoryRequest extends Equatable {
  const CreateUpdateLogisticPhotoCategoryRequest({this.id, required this.name});

  factory CreateUpdateLogisticPhotoCategoryRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateLogisticPhotoCategoryRequestFromJson(json);

  final int? id;
  final LocalizedValue name;

  @override
  List<Object?> get props => [id, name];

  Map<String, dynamic> toJson() => _$CreateUpdateLogisticPhotoCategoryRequestToJson(this);
}

@JsonSerializable(includeIfNull: true)
final class CreateUpdateLogisticDeliveryStatusRequest extends Equatable {
  const CreateUpdateLogisticDeliveryStatusRequest({
    this.id,
    required this.name,
    required this.icon,
    required this.datetime,
    required this.statusType,
  });

  factory CreateUpdateLogisticDeliveryStatusRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateLogisticDeliveryStatusRequestFromJson(json);

  final int? id;
  final LocalizedValue name;
  final int? icon;
  final String datetime;
  final String statusType;

  @override
  List<Object?> get props => [id, name, icon, datetime, statusType];

  Map<String, dynamic> toJson() => _$CreateUpdateLogisticDeliveryStatusRequestToJson(this);
}

@JsonSerializable(includeIfNull: true)
final class CreateUpdateLogisticDestinationRequest extends Equatable {
  const CreateUpdateLogisticDestinationRequest({
    this.id,
    required this.country,
    required this.city,
    required this.icon,
    required this.datetime,
  });

  factory CreateUpdateLogisticDestinationRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateLogisticDestinationRequestFromJson(json);

  final int? id;
  final LocalizedValue country;
  final LocalizedValue city;
  final int icon;
  final String datetime;

  @override
  List<Object?> get props => [id, country, city, icon, datetime];

  Map<String, dynamic> toJson() => _$CreateUpdateLogisticDestinationRequestToJson(this);
}

@JsonSerializable(includeIfNull: true)
final class UpdateLogisticInvoiceRequest extends Equatable {
  const UpdateLogisticInvoiceRequest({
    required this.id,
    required this.name,
    required this.template,
    required this.datetime,
    required this.vehicles,
    required this.data,
  });

  final int id;
  final String name;
  final String template;
  final String datetime;
  final List<VehicleInfo> vehicles;
  final LogisticInvoiceDetails data;

  factory UpdateLogisticInvoiceRequest.fromJson(Map<String, dynamic> json) =>
      _$UpdateLogisticInvoiceRequestFromJson(json);

  @override
  List<Object?> get props => [id, name, template, datetime, vehicles, data];

  Map<String, dynamic> toJson() => _$UpdateLogisticInvoiceRequestToJson(this);
}

@JsonSerializable()
final class VehicleInfo extends Equatable {
  const VehicleInfo({required this.vehicle});

  factory VehicleInfo.fromJson(Map<String, dynamic> json) => _$VehicleInfoFromJson(json);

  final int vehicle;

  @override
  List<Object?> get props => [vehicle];

  Map<String, dynamic> toJson() => _$VehicleInfoToJson(this);
}

@JsonSerializable()
final class CreateUpdateVehicleRequestData extends Equatable {
  const CreateUpdateVehicleRequestData({
    required this.id,
    required this.manufacturer,
    required this.model,
    required this.vin,
    required this.characteristics,
    required this.customer,
    required this.destination,
    this.history = const [],
    this.photos = const [],
    this.documents = const [],
    this.title,
    this.isKey = false,
    this.isHybrid = false,
    required this.containerNo,
  });

  factory CreateUpdateVehicleRequestData.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateVehicleRequestDataFromJson(json);

  final int? id;
  final String manufacturer;
  final String model;
  final String vin;
  final int? customer;
  final int? destination;
  final VehicleCharacteristics? characteristics;
  final PartialLogisticVehicleTitle? title;
  final bool isKey;
  final bool isHybrid;
  final String? containerNo;
  final List<Map<String, dynamic>> photos;
  final List<Map<String, dynamic>> history;
  final List<Map<String, dynamic>> documents;

  @override
  List<Object?> get props => [
    id,
    manufacturer,
    model,
    vin,
    characteristics,
    customer,
    destination,
    history,
    photos,
    documents,
    title,
    isKey,
    isHybrid,
    containerNo,
  ];

  Map<String, dynamic> toJson() => _$CreateUpdateVehicleRequestDataToJson(this);
}
