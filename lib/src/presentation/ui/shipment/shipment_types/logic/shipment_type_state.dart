import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/data/model/shipment/shipment_type_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class ShipmentTypeState extends PaginationState<ShipmentTypeData> {
  const ShipmentTypeState({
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
  ShipmentTypeState copyWith({
    bool? loading,
    List<ShipmentTypeData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
  }) {
    return ShipmentTypeState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
