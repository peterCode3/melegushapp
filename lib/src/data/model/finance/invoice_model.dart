import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'invoice_model.g.dart';

@JsonSerializable()
class FinanceInvoiceList extends Equatable {
  const FinanceInvoiceList({required this.page, this.results = const []});

  factory FinanceInvoiceList.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceListFromJson(json);

  final PageMetadata page;
  final List<FinanceInvoiceData> results;

  @override
  List<Object?> get props => [page, results];

  Map<String, dynamic> toJson() => _$FinanceInvoiceListToJson(this);
}

@JsonSerializable()
class CustomerFinanceInvoiceList extends Equatable {
  const CustomerFinanceInvoiceList({required this.page, this.results});

  factory CustomerFinanceInvoiceList.fromJson(Map<String, dynamic> json) => _$CustomerFinanceInvoiceListFromJson(json);

  final PageMetadata page;
  final FinanceStatusWiseInvoiceList? results;

  @override
  List<Object?> get props => [page, results];

  Map<String, dynamic> toJson() => _$CustomerFinanceInvoiceListToJson(this);
}

@JsonSerializable()
class FinanceStatusWiseInvoiceList extends Equatable {
  const FinanceStatusWiseInvoiceList({this.invoices = const []});

  factory FinanceStatusWiseInvoiceList.fromJson(Map<String, dynamic> json) =>
      _$FinanceStatusWiseInvoiceListFromJson(json);

  final List<PartialFinanceInvoiceData> invoices;

  @override
  List<Object?> get props => [invoices];

  Map<String, dynamic> toJson() => _$FinanceStatusWiseInvoiceListToJson(this);
}

@JsonSerializable()
class FinanceInvoiceFilterData extends Equatable {
  const FinanceInvoiceFilterData({this.customer = const []});

  final List<CustomerData> customer;

  factory FinanceInvoiceFilterData.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceFilterDataFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceInvoiceFilterDataToJson(this);

  @override
  List<Object?> get props => [customer];
}

abstract base class BaseFinanceInvoiceData extends BaseEntity {
  const BaseFinanceInvoiceData({
    required super.id,
    required this.name,
    required this.template,
    required this.datetime,
    required this.totalAmountInDefault,
    required this.paidInDefault,
    required this.balance,
    required this.currency,
    required this.status,
    this.items = const [],
    this.payments = const [],
  });

  final String name;
  final String? template;
  @dateTimeField
  final DateTime datetime;
  @JsonKey(fromJson: parseDouble)
  final double totalAmountInDefault;
  @JsonKey(fromJson: parseDouble)
  final double paidInDefault;
  final double balance;
  final CurrencyData currency;
  final InvoiceStatus status;
  final List<FinanceInvoiceItem> items;
  final List<FinanceInvoiceItem> payments;
}

@JsonEnum(valueField: 'value')
enum InvoiceStatus {
  unpaid('unpaid'),
  paid('paid'),
  partiallyPaid('partially_paid');

  final String value;

  const InvoiceStatus(this.value);
}

@JsonSerializable()
final class FinanceInvoiceData extends BaseFinanceInvoiceData {
  const FinanceInvoiceData({
    required super.id,
    required super.name,
    required super.template,
    required this.customer,
    required super.datetime,
    required super.totalAmountInDefault,
    required super.paidInDefault,
    required super.balance,
    required super.currency,
    required super.status,
    super.items = const [],
    super.payments = const [],
  });

  factory FinanceInvoiceData.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceDataFromJson(json);

  final CustomerData? customer;

  @override
  List<Object?> get props => [
    id,
    name,
    template,
    customer,
    datetime,
    totalAmountInDefault,
    paidInDefault,
    balance,
    currency,
    status,
    items,
    payments,
  ];

  Map<String, dynamic> toJson() => _$FinanceInvoiceDataToJson(this);
}

@JsonSerializable()
final class FinanceInvoiceItem extends BaseEntity {
  const FinanceInvoiceItem({
    required super.id,
    required this.invoice,
    required this.description,
    required this.currency,
    required this.exchangeRate,
    required this.amountInCurrency,
    required this.amountInDefault,
    this.datetime,
  });

  final int invoice;
  final String? description;
  final String currency;
  @JsonKey(fromJson: parseDouble)
  final double exchangeRate;
  @JsonKey(fromJson: parseDouble)
  final double amountInCurrency;
  @JsonKey(fromJson: parseDouble)
  final double amountInDefault;
  @dateTimeFieldNullable
  final DateTime? datetime;

  factory FinanceInvoiceItem.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceItemFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceInvoiceItemToJson(this);

  @override
  List<Object?> get props => [
    id,
    invoice,
    description,
    currency,
    exchangeRate,
    amountInCurrency,
    amountInDefault,
    datetime,
  ];
}

@JsonSerializable()
class FinanceInvoiceExtraData extends Equatable {
  const FinanceInvoiceExtraData({required this.footer, required this.header});

  final String? footer;
  final String? header;

  factory FinanceInvoiceExtraData.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceExtraDataFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceInvoiceExtraDataToJson(this);

  @override
  List<Object?> get props => [footer, header];
}

@JsonSerializable()
class FinanceInvoiceFormData extends Equatable {
  const FinanceInvoiceFormData({
    required this.data,
    this.customer = const [],
    this.currency = const [],
    this.detailTemplates = const [],
    required this.primaryCurrency,
  });

  final PartialFinanceInvoiceData? data;
  final List<CustomerData> customer;
  final List<CurrencyData> currency;
  final List<FinanceInvoiceTemplateData> detailTemplates;
  final CurrencyData primaryCurrency;

  factory FinanceInvoiceFormData.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceFormDataFromJson(json);

  Map<String, dynamic> toJson() => _$FinanceInvoiceFormDataToJson(this);

  @override
  List<Object?> get props => [data, customer, currency, detailTemplates, primaryCurrency];
}

@JsonSerializable()
final class PartialFinanceInvoiceData extends BaseFinanceInvoiceData {
  PartialFinanceInvoiceData({
    required super.id,
    required super.name,
    required super.template,
    required this.customer,
    required super.datetime,
    required this.data,
    required super.status,
    required super.items,
    required super.payments,
    required super.totalAmountInDefault,
    required super.paidInDefault,
    required super.balance,
    required super.currency,
  });

  final int customer;
  final FinanceInvoiceExtraData? data;

  factory PartialFinanceInvoiceData.fromJson(Map<String, dynamic> json) => _$PartialFinanceInvoiceDataFromJson(json);

  Map<String, dynamic> toJson() => _$PartialFinanceInvoiceDataToJson(this);

  @override
  List<Object?> get props => [
    id,
    name,
    template,
    customer,
    datetime,
    data,
    status,
    items,
    payments,
    totalAmountInDefault,
    paidInDefault,
    balance,
    currency,
  ];
}

@JsonSerializable()
class PartialFinanceInvoiceItem extends Equatable {
  const PartialFinanceInvoiceItem({
    required this.id,
    required this.invoice,
    required this.description,
    required this.currency,
    required this.exchangeRate,
    required this.amountInCurrency,
    required this.amountInDefault,
    this.datetime,
  });

  final int? id;
  final int? invoice;
  final String? description;
  final String currency;
  final double exchangeRate;
  final double amountInCurrency;
  final double amountInDefault;
  final DateTime? datetime;

  factory PartialFinanceInvoiceItem.fromJson(Map<String, dynamic> json) => _$PartialFinanceInvoiceItemFromJson(json);

  Map<String, dynamic> toJson() => _$PartialFinanceInvoiceItemToJson(this);

  @override
  List<Object?> get props => [
    id,
    invoice,
    description,
    currency,
    exchangeRate,
    amountInCurrency,
    amountInDefault,
    datetime,
  ];
}
