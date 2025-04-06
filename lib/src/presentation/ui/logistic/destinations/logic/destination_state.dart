import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/destination_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticDestinationState extends PaginationState<LogisticDestinationData> {
  const LogisticDestinationState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const LogisticDestinationFilter(),
  });

  final LogisticDestinationFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  LogisticDestinationState copyWith({
    bool? loading,
    List<LogisticDestinationData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    LogisticDestinationFilter? filter,
  }) {
    return LogisticDestinationState(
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

final class LogisticDestinationFilter extends Equatable {
  const LogisticDestinationFilter();

  @override
  List<Object?> get props => [];
}