import 'package:equatable/equatable.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticVehicleListState extends PaginationState<LogisticVehicleData> {
  const LogisticVehicleListState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filterData = const DataState(),
    this.filter = const CustomerLogisticVehiclesFilter(),
  });

  final DataState<LogisticVehicleFilterData> filterData;
  final CustomerLogisticVehiclesFilter filter;

  @override
  List<Object?> get props => super.props..addAll([filter, filterData]);

  @override
  LogisticVehicleListState copyWith({
    bool? loading,
    List<LogisticVehicleData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    DataState<LogisticVehicleFilterData>? filterData,
    CustomerLogisticVehiclesFilter? filter,
  }) {
    return LogisticVehicleListState(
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

final class CustomerLogisticVehiclesFilter extends Equatable {
  const CustomerLogisticVehiclesFilter({this.status, this.destination});

  final int? status;
  final int? destination;

  @override
  List<Object?> get props => [status, destination];
}
