import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

part 'photo_category_model.g.dart';

@JsonSerializable()
class LogisticPhotoCategoryList extends Equatable {
  const LogisticPhotoCategoryList({required this.page, required this.results});

  final PageMetadata? page;
  final List<LogisticPhotoCategoryData>? results;

  factory LogisticPhotoCategoryList.fromJson(Map<String, dynamic> json) => _$LogisticPhotoCategoryListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticPhotoCategoryListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

@JsonSerializable()
final class LogisticPhotoCategoryData extends BaseEntity {
  const LogisticPhotoCategoryData({required super.id, required this.name});

  final LocalizedValue? name;

  factory LogisticPhotoCategoryData.fromJson(Map<String, dynamic> json) => _$LogisticPhotoCategoryDataFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticPhotoCategoryDataToJson(this);

  @override
  List<Object?> get props => [id, name];
}
