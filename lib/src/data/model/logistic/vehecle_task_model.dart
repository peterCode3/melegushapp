import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:melegush/src/data/data.dart';

part 'vehecle_task_model.g.dart';

@JsonSerializable()
class LogisticVehicleTaskList extends Equatable {
  const LogisticVehicleTaskList({required this.page, required this.results});

  final PageMetadata? page;
  ///TODO : Add Result Datatype When its Available
  final List<dynamic>? results;

  factory LogisticVehicleTaskList.fromJson(Map<String, dynamic> json) => _$LogisticVehicleTaskListFromJson(json);

  Map<String, dynamic> toJson() => _$LogisticVehicleTaskListToJson(this);

  @override
  List<Object?> get props => [page, results];
}

