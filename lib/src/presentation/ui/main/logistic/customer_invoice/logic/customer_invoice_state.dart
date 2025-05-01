import 'package:equatable/equatable.dart';
import 'package:melegush/src/core/base/base_state.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticCustomerInvoiceState extends PaginationState<LogisticCustomerInvoiceData> {
  const LogisticCustomerInvoiceState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filterData = const DataState(),
    this.filter = const LogisticCustomerInvoiceFilter(),
  });

  final DataState<LogisticCustomerInvoiceFilterData> filterData;
  final LogisticCustomerInvoiceFilter filter;

  @override
  List<Object?> get props => super.props..addAll([filter, filterData]);

  @override
  LogisticCustomerInvoiceState copyWith({
    bool? loading,
    List<LogisticCustomerInvoiceData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    DataState<LogisticCustomerInvoiceFilterData>? filterData,
    LogisticCustomerInvoiceFilter? filter,
  }) {
    return LogisticCustomerInvoiceState(
      loading: loading ?? this.loading,
      data: data ?? this.data,
      error: error ?? this.error,
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      filterData: filterData ?? this.filterData,
      filter: filter ?? this.filter,
    );
  }
}

final class LogisticCustomerInvoiceFilter extends Equatable {
  const LogisticCustomerInvoiceFilter({this.types = const {}});

  final Set<int> types;

  @override
  List<Object?> get props => [types];
}
