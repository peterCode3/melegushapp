import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/photo_category_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticPhotoCategoriesState extends PaginationState<LogisticPhotoCategoryData> {
  const LogisticPhotoCategoriesState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const LogisticPhotoCategoriesFilter(),
  });

  final LogisticPhotoCategoriesFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  LogisticPhotoCategoriesState copyWith({
    bool? loading,
    List<LogisticPhotoCategoryData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    LogisticPhotoCategoriesFilter? filter,
  }) {
    return LogisticPhotoCategoriesState(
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

final class LogisticPhotoCategoriesFilter extends Equatable {
  const LogisticPhotoCategoriesFilter();

  @override
  List<Object?> get props => [];
}