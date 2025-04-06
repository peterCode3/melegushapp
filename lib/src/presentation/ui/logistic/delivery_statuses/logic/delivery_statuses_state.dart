import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/delivery_status_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticDeliveryStatusState extends PaginationState<LogisticDeliveryStatusData> {
  const LogisticDeliveryStatusState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const LogisticDeliveryStatusFilter(),
  });

  final LogisticDeliveryStatusFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  LogisticDeliveryStatusState copyWith({
    bool? loading,
    List<LogisticDeliveryStatusData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    LogisticDeliveryStatusFilter? filter,
  }) {
    return LogisticDeliveryStatusState(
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

final class LogisticDeliveryStatusFilter extends Equatable {
  const LogisticDeliveryStatusFilter();

  @override
  List<Object?> get props => [];
}