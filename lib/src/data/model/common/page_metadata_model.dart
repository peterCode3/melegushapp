import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'page_metadata_model.g.dart';

@JsonSerializable()
final class PageMetadata extends Equatable {
  const PageMetadata({required this.current, required this.size, required this.count, required this.totalPages});

  const PageMetadata.initial() : this(current: 0, size: 0, count: 0, totalPages: 0);

  factory PageMetadata.fromJson(Map<String, dynamic> json) => _$PageMetadataFromJson(json);

  final int current;
  final int size;
  final int count;
  final int totalPages;

  @override
  List<Object?> get props => [current, size, count, totalPages];

  Map<String, dynamic> toJson() => _$PageMetadataToJson(this);
}
