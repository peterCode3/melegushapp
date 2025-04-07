import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'invoice_model.g.dart';

@JsonSerializable()
class LogisticInvoiceList extends Equatable {
  const LogisticInvoiceList({required this.page, this.results = const []});

  final PageMetadata page;
  final List<LogisticInvoiceData> results;

  factory LogisticInvoiceList.fromJson(Map<String, dynamic> json) => _$LogisticInvoiceListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticInvoiceListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class LogisticInvoiceData extends BaseEntity {
  const LogisticInvoiceData({
    required super.id,
    required this.name,
    required this.datetime,
    required this.template,
    this.vehicles = const [],
    this.count = 0,
    this.data,
  });

  final String name;
  @dateTimeField
  final DateTime datetime;
  final String template;
  final List<LogisticInvoiceVehicleData> vehicles;
  final int count;
  final LogisticInvoiceDetails? data;

  factory LogisticInvoiceData.fromJson(Map<String, dynamic> json) => _$LogisticInvoiceDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticInvoiceDataToJson(this);

  @override
  List<Object?> get props => [id, name, datetime, template, vehicles, count, data];
}

@JsonSerializable()
final class LogisticInvoiceDetails extends Equatable {
  const LogisticInvoiceDetails({
    required this.consignee,
    required this.destination,
    required this.header,
    required this.footer,
  });

  factory LogisticInvoiceDetails.fromJson(Map<String, dynamic> json) => _$LogisticInvoiceDetailsFromJson(json);

  final String consignee;
  final String destination;
  final String header;
  final String footer;

  @override
  List<Object?> get props => [consignee, destination, header, footer];

  Map<String, dynamic> toJson() => _$LogisticInvoiceDetailsToJson(this);
}

@JsonSerializable()
final class LogisticInvoiceVehicleData extends BaseEntity {
  const LogisticInvoiceVehicleData({required super.id, required this.vehicle});

  factory LogisticInvoiceVehicleData.fromJson(Map<String, dynamic> json) => _$LogisticInvoiceVehicleDataFromJson(json);

  final LogisticVehicleData vehicle;

  @override
  List<Object?> get props => [vehicle];

  Map<String, dynamic> toJson() => _$LogisticInvoiceVehicleDataToJson(this);
}

@JsonSerializable()
class LogisticInvoiceFormData extends Equatable {
  const LogisticInvoiceFormData({this.data, this.templates = const []});

  final LogisticInvoiceData? data;
  final List<String> templates;

  factory LogisticInvoiceFormData.fromJson(Map<String, dynamic> json) => _$LogisticInvoiceFormDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticInvoiceFormDataToJson(this);

  @override
  List<Object?> get props => [data, templates];
}
