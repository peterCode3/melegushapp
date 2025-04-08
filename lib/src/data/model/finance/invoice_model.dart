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
final class FinanceInvoiceData extends BaseEntity {
  const FinanceInvoiceData({
    required super.id,
    required this.name,
    required this.template,
    required this.customer,
    required this.datetime,
    required this.totalAmountInDefault,
    required this.paidInDefault,
    required this.balance,
    required this.currency,
    required this.status,
    required this.items,
    required this.payments,
  });

  factory FinanceInvoiceData.fromJson(Map<String, dynamic> json) => _$FinanceInvoiceDataFromJson(json);

  final String name;
  final String? template;
  final CustomerData? customer;
  @dateTimeField
  final DateTime datetime;
  @JsonKey(fromJson: parseDouble)
  final double totalAmountInDefault;
  @JsonKey(fromJson: parseDouble)
  final double paidInDefault;
  final double balance;
  final CurrencyData currency;
  final String status;
  final List<FinanceInvoiceItem>? items;
  final List<FinanceInvoiceItem>? payments;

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
