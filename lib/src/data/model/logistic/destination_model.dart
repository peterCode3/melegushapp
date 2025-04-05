import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/base/base_entity.dart';
import 'package:melegush/src/data/data.dart';

part 'destination_model.g.dart';

@JsonSerializable()
class LogisticDestinationList extends Equatable {
  const LogisticDestinationList({required this.page, required this.results});

  final PageMetadata page;
  final List<LogisticDestinationData>? results;

  factory LogisticDestinationList.fromJson(Map<String, dynamic> json) => _$LogisticDestinationListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticDestinationListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class LogisticDestinationData extends BaseEntity {
  const LogisticDestinationData({required super.id, required this.country, required this.city, required this.icon});

  final LocalizedValue? country;
  final LocalizedValue? city;
  final FileAttachment? icon;

  factory LogisticDestinationData.fromJson(Map<String, dynamic> json) => _$LogisticDestinationDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticDestinationDataToJson(this);

  @override
  List<Object?> get props => [id, country, city, icon];
}
