import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import '../common/page_metadata_model.dart';

part 'group_model.g.dart';

@JsonSerializable()
class GroupList extends Equatable {
  const GroupList({required this.page, required this.results});

  factory GroupList.fromJson(Map<String, dynamic> json) => _$GroupListFromJson(json);

  final PageMetadata? page;
  final List<GroupData>? results;

  @override
  List<Object?> get props => [page, results];

  Map<String, dynamic> toJson() => _$GroupListToJson(this);
}

@JsonSerializable()
class GroupData extends Equatable {
  const GroupData({required this.id, required this.title, required this.name, this.permissions = const []});

  final int id;
  final String title;
  final String name;
  final List<int> permissions;

  factory GroupData.fromJson(Map<String, dynamic> json) => _$GroupDataFromJson(json);

  Map<String, dynamic> toJson() => _$GroupDataToJson(this);

  @override
  List<Object?> get props => [id, title, name, permissions];
}
