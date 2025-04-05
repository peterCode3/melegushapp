import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'invoice_model.g.dart';

@JsonSerializable()
class LogisticInvoiceList extends Equatable {
  const LogisticInvoiceList({required this.page, required this.results});

  final PageMetadata? page;
  final List<LogisticInvoiceData>? results;

  factory LogisticInvoiceList.fromJson(Map<String, dynamic> json) => _$LogisticInvoiceListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticInvoiceListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
class LogisticInvoiceData extends Equatable {
  const LogisticInvoiceData({
    required this.id,
    required this.name,
    required this.datetime,
    required this.template,
    required this.count,
  });

  final int id;
  final String name;
  final DateTime? datetime;
  final String template;
  final int count;

  factory LogisticInvoiceData.fromJson(Map<String, dynamic> json) => _$LogisticInvoiceDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticInvoiceDataToJson(this);

  @override
  List<Object?> get props => [id, name, datetime, template, count];
}
