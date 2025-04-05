import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

part 'customer_invoice_model.g.dart';

@JsonSerializable()
class LogisticCustomerInvoiceList extends Equatable {
  const LogisticCustomerInvoiceList({required this.page, required this.results});

  final PageMetadata? page;
  final List<LogisticCustomerInvoiceData>? results;

  factory LogisticCustomerInvoiceList.fromJson(Map<String, dynamic> json) =>
      _$LogisticCustomerInvoiceListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticCustomerInvoiceListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class LogisticCustomerInvoiceData extends BaseEntity {
  const LogisticCustomerInvoiceData({required super.id, required this.type, required this.date, required this.file});

  final Type? type;
  final DateTime? date;
  final FileAttachment? file;

  factory LogisticCustomerInvoiceData.fromJson(Map<String, dynamic> json) =>
      _$LogisticCustomerInvoiceDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticCustomerInvoiceDataToJson(this);

  @override
  List<Object?> get props => [id, type, date, file];
}

@JsonSerializable()
final class Type extends BaseEntity {
  const Type({required super.id, required this.name});

  final String name;

  factory Type.fromJson(Map<String, dynamic> json) => _$TypeFromJson(json);

  Map<String, dynamic> toJson() => _$TypeToJson(this);

  @override
  List<Object?> get props => [id, name];
}
