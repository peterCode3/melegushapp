import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'my_task_model.g.dart';

@JsonSerializable()
class LogisticMyTaskList extends Equatable {
  const LogisticMyTaskList({required this.page, required this.results});

  final PageMetadata? page;
  ///TODO : Add Result Datatype When its Available
  final List<dynamic>? results;

  factory LogisticMyTaskList.fromJson(Map<String, dynamic> json) => _$LogisticMyTaskListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticMyTaskListToJson(this);

  @override
  List<Object?> get props => [page, results];
}