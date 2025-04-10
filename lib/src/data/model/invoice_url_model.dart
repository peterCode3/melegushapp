import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invoice_url_model.g.dart';

@JsonSerializable()
final class InvoiceUrlData extends Equatable {
  const InvoiceUrlData({required this.file});

  factory InvoiceUrlData.fromJson(Map<String, dynamic> json) => _$InvoiceUrlDataFromJson(json);

  final String file;

  @override
  List<Object?> get props => [file];

  Map<String, dynamic> toJson() => _$InvoiceUrlDataToJson(this);
}
