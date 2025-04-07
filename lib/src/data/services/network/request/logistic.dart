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
    this.type,
    this.status,
    this.groups,
  });

  factory LogisticVehicleListRequest.fromJson(Map<String, dynamic> json) => _$LogisticVehicleListRequestFromJson(json);

  final int page;
  final int pageSize;
  final String? search;
  final String? status;
  final String? groups;
  final String? type;

  @override
  List<Object?> get props => [page, pageSize, search, status, groups, type];

  Map<String, dynamic> toJson() => _$LogisticVehicleListRequestToJson(this);
}

@JsonSerializable()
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

@JsonSerializable()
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

@JsonSerializable()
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

@JsonSerializable()
final class CreateUpdateLogisticDeliveryStatusRequest extends Equatable {
  const CreateUpdateLogisticDeliveryStatusRequest({
    this.id,
    required this.name,
    required this.icon,
    required this.datetime,
  });

  factory CreateUpdateLogisticDeliveryStatusRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateUpdateLogisticDeliveryStatusRequestFromJson(json);

  final int? id;
  final LocalizedValue name;
  final int icon;
  final String datetime;

  @override
  List<Object?> get props => [id, name, icon, datetime];

  Map<String, dynamic> toJson() => _$CreateUpdateLogisticDeliveryStatusRequestToJson(this);
}

@JsonSerializable()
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
