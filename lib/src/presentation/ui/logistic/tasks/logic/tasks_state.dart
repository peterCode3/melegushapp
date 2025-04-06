import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/vehicle_task_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticTasksState extends PaginationState<LogisticVehicleTaskData> {
  const LogisticTasksState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const LogisticTasksFilter(),
  });

  final LogisticTasksFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  LogisticTasksState copyWith({
    bool? loading,
    List<LogisticVehicleTaskData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    LogisticTasksFilter? filter,
  }) {
    return LogisticTasksState(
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

final class LogisticTasksFilter extends Equatable {
  const LogisticTasksFilter();

  @override
  List<Object?> get props => [];
}
