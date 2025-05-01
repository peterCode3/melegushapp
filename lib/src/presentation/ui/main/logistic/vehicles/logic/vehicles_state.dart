import 'package:equatable/equatable.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticVehiclesState extends PaginationState<LogisticVehicleData> {
  const LogisticVehiclesState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filterData = const DataState(),
    this.filter = const LogisticVehiclesFilter(),
  });

  final DataState<LogisticVehicleFilterData> filterData;
  final LogisticVehiclesFilter filter;

  @override
  List<Object?> get props => super.props..addAll([filter, filterData]);

  @override
  LogisticVehiclesState copyWith({
    bool? loading,
    List<LogisticVehicleData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    DataState<LogisticVehicleFilterData>? filterData,
    LogisticVehiclesFilter? filter,
  }) {
    return LogisticVehiclesState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      filterData: filterData ?? this.filterData,
      filter: filter ?? this.filter,
    );
  }
}

final class LogisticVehiclesFilter extends Equatable {
  const LogisticVehiclesFilter({this.customer, this.status, this.destination});

  final int? status;
  final int? customer;
  final int? destination;

  @override
  List<Object?> get props => [status, customer, destination];
}
