import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invoice_count.g.dart';

@JsonSerializable()
class FinanceInvoicesCount extends Equatable {
  const FinanceInvoicesCount({this.statusCounts = const InvoicesStatusCounts(), this.totalPaidAmount = 0});

  factory FinanceInvoicesCount.fromJson(Map<String, dynamic> json) => _$FinanceInvoicesCountFromJson(json);

  final InvoicesStatusCounts statusCounts;
  final int totalPaidAmount;

  @override
  List<Object?> get props => [statusCounts, totalPaidAmount];

  Map<String, dynamic> toJson() => _$FinanceInvoicesCountToJson(this);
}

@JsonSerializable()
class InvoicesStatusCounts extends Equatable {
  const InvoicesStatusCounts({this.paid = 0, this.partiallyPaid = 0, this.unpaid = 0});

  factory InvoicesStatusCounts.fromJson(Map<String, dynamic> json) => _$InvoicesStatusCountsFromJson(json);

  final int paid;
  final int partiallyPaid;
  final int unpaid;

  @override
  List<Object?> get props => [paid, partiallyPaid, unpaid];

  Map<String, dynamic> toJson() => _$InvoicesStatusCountsToJson(this);
}
