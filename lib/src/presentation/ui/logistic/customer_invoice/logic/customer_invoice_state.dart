import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/customer_invoice_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticCustomerInvoiceState extends PaginationState<LogisticCustomerInvoiceData> {
  const LogisticCustomerInvoiceState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const LogisticCustomerInvoiceFilter(),
  });

  final LogisticCustomerInvoiceFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  LogisticCustomerInvoiceState copyWith({
    bool? loading,
    List<LogisticCustomerInvoiceData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    LogisticCustomerInvoiceFilter? filter,
  }) {
    return LogisticCustomerInvoiceState(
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

final class LogisticCustomerInvoiceFilter extends Equatable {
  const LogisticCustomerInvoiceFilter();

  @override
  List<Object?> get props => [];
}