import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/shipment/shipment_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class ShipmentsState extends PaginationState<ShipmentData> {
  const ShipmentsState({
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
  ShipmentsState copyWith({
    bool? loading,
    List<ShipmentData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
  }) {
    return ShipmentsState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
