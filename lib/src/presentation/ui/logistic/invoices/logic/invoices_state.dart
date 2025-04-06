import 'package:equatable/equatable.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/invoice_model.dart';
import 'package:melegush/src/presentation/logic/pagination.dart';

final class LogisticInvoicesState extends PaginationState<LogisticInvoiceData> {
  const LogisticInvoicesState({
    super.loading,
    super.error,
    super.data,
    super.metadata = const PageMetadata.initial(),
    super.currentPage = 1,
    super.searchQuery = '',
    this.filter = const LogisticInvoicesFilter(),
  });

  final LogisticInvoicesFilter filter;

  @override
  List<Object?> get props => super.props..addAll([metadata, currentPage, searchQuery, filter]);

  @override
  LogisticInvoicesState copyWith({
    bool? loading,
    List<LogisticInvoiceData>? data,
    Object? error,
    PageMetadata? metadata,
    int? currentPage,
    String? searchQuery,
    LogisticInvoicesFilter? filter,
  }) {
    return LogisticInvoicesState(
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

final class LogisticInvoicesFilter extends Equatable {
  const LogisticInvoicesFilter();

  @override
  List<Object?> get props => [];
}