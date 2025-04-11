import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

part 'customer_invoice_model.g.dart';

@JsonSerializable()
class LogisticCustomerInvoiceList extends Equatable {
  const LogisticCustomerInvoiceList({required this.page, this.results = const []});

  factory LogisticCustomerInvoiceList.fromJson(Map<String, dynamic> json) =>
      _$LogisticCustomerInvoiceListFromJson(json);

  final PageMetadata page;
  final List<LogisticCustomerInvoiceData> results;

  @override
  List<Object?> get props => [page, results];

  Map<String, dynamic> toJson() => _$LogisticCustomerInvoiceListToJson(this);
}

@JsonSerializable()
final class LogisticCustomerInvoiceData extends BaseEntity {
  const LogisticCustomerInvoiceData({required super.id, required this.type, required this.date, required this.file});

  factory LogisticCustomerInvoiceData.fromJson(Map<String, dynamic> json) =>
      _$LogisticCustomerInvoiceDataFromJson(json);

  final CustomerInvoiceType type;
  @dateField
  final DateTime date;
  final FileAttachment file;

  @override
  List<Object?> get props => [id, type, date, file];

  Map<String, dynamic> toJson() => _$LogisticCustomerInvoiceDataToJson(this);
}

@JsonSerializable()
class LogisticCustomerInvoiceFilterData extends Equatable {
  const LogisticCustomerInvoiceFilterData({this.type = const []});

  factory LogisticCustomerInvoiceFilterData.fromJson(Map<String, dynamic> json) =>
      _$LogisticCustomerInvoiceFilterDataFromJson(json);

  final List<CustomerInvoiceType> type;

  @override
  List<Object?> get props => [type];

  Map<String, dynamic> toJson() => _$LogisticCustomerInvoiceFilterDataToJson(this);
}

@JsonSerializable()
final class CustomerInvoiceType extends BaseEntity {
  const CustomerInvoiceType({required super.id, required this.name});

  factory CustomerInvoiceType.fromJson(Map<String, dynamic> json) => _$CustomerInvoiceTypeFromJson(json);

  final String name;

  @override
  List<Object?> get props => [id, name];

  Map<String, dynamic> toJson() => _$CustomerInvoiceTypeToJson(this);
}

@JsonSerializable()
class LogisticCustomerInvoiceFormData extends Equatable {
  const LogisticCustomerInvoiceFormData({this.type = const []});

  factory LogisticCustomerInvoiceFormData.fromJson(Map<String, dynamic> json) =>
      _$LogisticCustomerInvoiceFormDataFromJson(json);

  final List<CustomerInvoiceType> type;

  @override
  List<Object?> get props => [type];

  Map<String, dynamic> toJson() => _$LogisticCustomerInvoiceFormDataToJson(this);
}
