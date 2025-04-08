import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/finance/customer_invoice_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class FinanceCustomerInvoiceState extends PaginationState<FinanceCustomerInvoiceData> {
  const FinanceCustomerInvoiceState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const FinanceCustomerInvoiceFilter(),
  });

  final FinanceCustomerInvoiceFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  FinanceCustomerInvoiceState copyWith({
    bool? loading,
    List<FinanceCustomerInvoiceData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    FinanceCustomerInvoiceFilter? filter,
  }) {
    return FinanceCustomerInvoiceState(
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

final class FinanceCustomerInvoiceFilter extends Equatable {
  const FinanceCustomerInvoiceFilter();

  @override
  List<Object?> get props => [];
}
