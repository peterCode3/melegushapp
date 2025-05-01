import 'package:equatable/equatable.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class FinanceCustomerInvoiceState extends PaginationState<FinanceInvoiceData> {
  const FinanceCustomerInvoiceState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const FinanceCustomerInvoiceFilter(),
    this.filterData = const DataState(),
  });

  final DataState<FinanceInvoiceFilterData> filterData;
  final FinanceCustomerInvoiceFilter filter;

  @override
  List<Object?> get props => super.props..addAll([filter, filterData]);

  @override
  FinanceCustomerInvoiceState copyWith({
    bool? loading,
    List<FinanceInvoiceData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    FinanceCustomerInvoiceFilter? filter,
    DataState<FinanceInvoiceFilterData>? filterData,
  }) {
    return FinanceCustomerInvoiceState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      filterData: filterData ?? this.filterData,
    );
  }
}

final class FinanceCustomerInvoiceFilter extends Equatable {
  const FinanceCustomerInvoiceFilter({this.status = const [], this.startDate, this.endDate, this.customers = const {}});

  final List<InvoiceStatus> status;
  final DateTime? startDate;
  final DateTime? endDate;
  final Set<CustomerData> customers;

  @override
  List<Object?> get props => [status, startDate, endDate, customers];
}
