import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/my_task_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticMyVehicleTasksState extends PaginationState<LogisticMyVehicleTaskData> {
  const LogisticMyVehicleTasksState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const LogisticMyVehicleTasksFilter(),
  });

  final LogisticMyVehicleTasksFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  LogisticMyVehicleTasksState copyWith({
    bool? loading,
    List<LogisticMyVehicleTaskData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    LogisticMyVehicleTasksFilter? filter,
  }) {
    return LogisticMyVehicleTasksState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
    );
  }
}

final class LogisticMyVehicleTasksFilter extends Equatable {
  const LogisticMyVehicleTasksFilter();

  @override
  List<Object?> get props => [];
}