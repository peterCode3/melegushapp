import 'package:equatable/equatable.dart';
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
    this.filter = const LogisticVehiclesFilter(),
  });

  final LogisticVehiclesFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  LogisticVehiclesState copyWith({
    bool? loading,
    List<LogisticVehicleData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    LogisticVehiclesFilter? filter,
  }) {
    return LogisticVehiclesState(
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

final class LogisticVehiclesFilter extends Equatable {
  const LogisticVehiclesFilter();

  @override
  List<Object?> get props => [];
}