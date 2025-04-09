import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class FinanceInvoiceState extends PaginationState<FinanceInvoiceData> {
  const FinanceInvoiceState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const FinanceInvoiceFilter(),
  });

  final FinanceInvoiceFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  FinanceInvoiceState copyWith({
    bool? loading,
    List<FinanceInvoiceData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    FinanceInvoiceFilter? filter,
  }) {
    return FinanceInvoiceState(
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

final class FinanceInvoiceFilter extends Equatable {
  const FinanceInvoiceFilter({this.status = const [], this.startDate, this.endDate});

  final List<InvoiceStatus> status;
  final DateTime? startDate;
  final DateTime? endDate;

  @override
  List<Object?> get props => [status, startDate, endDate];
}
