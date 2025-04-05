import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';

base class PaginationState<T extends Object?> extends ListState<T> {
  const PaginationState({
    super.loading,
    super.error,
    super.data,
    this.metadata = const PageMetadata.initial(),
    this.currentPage = 1,
    this.searchQuery = '',
  });

  final PageMetadata metadata;
  final int currentPage;
  final String searchQuery;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery]);

  @override
  PaginationState<T> copyWith({
    bool? loading,
    List<T>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
  }) {
    return PaginationState<T>(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
