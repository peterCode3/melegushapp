import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';

import 'common/file_attachment_model.dart';

part 'currency_model.g.dart';

@JsonSerializable()
final class CurrencyData extends BaseEntity {
  const CurrencyData({required super.id, required this.name, required this.code, required this.icon});

  final String name;
  final String code;
  final FileAttachment? icon;

  factory CurrencyData.fromJson(Map<String, dynamic> json) => _$CurrencyDataFromJson(json);

  Map<String, dynamic> toJson() => _$CurrencyDataToJson(this);

  @override
  List<Object?> get props => [id, name, code, icon];
}
