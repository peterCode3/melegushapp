import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/data/model/shipment/vehicle_task_type_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class VehicleTaskTypeState extends PaginationState<VehicleTaskTypeData> {
  const VehicleTaskTypeState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
  });

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery]);

  @override
  VehicleTaskTypeState copyWith({
    bool? loading,
    List<VehicleTaskTypeData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
  }) {
    return VehicleTaskTypeState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
