import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class FinanceInvoiceTemplateState extends PaginationState<FinanceInvoiceTemplateData> {
  const FinanceInvoiceTemplateState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const FinanceInvoiceTemplateFilter(),
  });

  final FinanceInvoiceTemplateFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  FinanceInvoiceTemplateState copyWith({
    bool? loading,
    List<FinanceInvoiceTemplateData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    FinanceInvoiceTemplateFilter? filter,
  }) {
    return FinanceInvoiceTemplateState(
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

final class FinanceInvoiceTemplateFilter extends Equatable {
  const FinanceInvoiceTemplateFilter();

  @override
  List<Object?> get props => [];
}
