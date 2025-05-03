import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/customer_invoice_list_bloc.dart';

class LogisticCustomerInvoiceListScreen extends StatelessWidget {
  const LogisticCustomerInvoiceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticCustomerInvoiceListBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _LogisticCustomerInvoiceListView(),
    );
  }
}

class _LogisticCustomerInvoiceListView extends StatelessWidget {
  const _LogisticCustomerInvoiceListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.customerInvoicesScreenTitle)),
      body: const _LogisticCustomerInvoiceListContentView(),
    );
  }
}

class _LogisticCustomerInvoiceListContentView extends StatefulWidget {
  const _LogisticCustomerInvoiceListContentView();

  @override
  State<_LogisticCustomerInvoiceListContentView> createState() => _LogisticCustomerInvoiceListContentViewState();
}

class _LogisticCustomerInvoiceListContentViewState extends State<_LogisticCustomerInvoiceListContentView> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;
    final mediaQueryPadding = context.mediaQueryPadding;
    final data = context.select<LogisticCustomerInvoiceListBloc, List<LogisticCustomerInvoiceData>>(
      (bloc) => bloc.state.data,
    );
    final loading = context.select<LogisticCustomerInvoiceListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<LogisticCustomerInvoiceListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<LogisticCustomerInvoiceListBloc>().add(const PaginationListLoadMore()),
        child: CustomScrollView(
          slivers: [
            SliverSafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.all(Spacing.medium),
              sliver: SliverToBoxAdapter(
                child: SearchInputField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  hintText: localizations.searchFieldHint,
                  onChanged: (value) {
                    context.read<LogisticCustomerInvoiceListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<LogisticCustomerInvoiceListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<LogisticCustomerInvoiceListBloc>().add(
                      const PaginationListSearchQueryChanged(query: ''),
                    );
                  },
                ),
              ),
            ),
            if (data.isNotEmpty)
              SliverSafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
                sliver: SliverList.separated(
                  itemCount: data.length,
                  separatorBuilder: (context, index) {
                    return const Gap(Spacing.medium);
                  },
                  itemBuilder: (context, index) {
                    final photoCategory = data[index];
                    return _PhotoCategoryItemView(data: photoCategory);
                  },
                ),
              )
            else if (!loading)
              SliverSafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.all(Spacing.normal),
                sliver: SliverToBoxAdapter(child: EmptyDataView(title: context.localizations.noDataFoundMessage)),
              ),
            if (loading)
              const SliverSafeArea(
                top: false,
                bottom: false,
                minimum: EdgeInsets.all(Spacing.normal),
                sliver: SliverToBoxAdapter(child: LoadingIndicator()),
              ),
            SliverGap(mediaQueryPadding.bottom + Spacing.medium),
          ],
        ),
      ),
    );
  }
}

class _PhotoCategoryItemView extends StatelessWidget {
  const _PhotoCategoryItemView({required this.data});

  final LogisticCustomerInvoiceData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    final fileSizeInBytes = data.file.fileSize;
    final fileSizeInKb = fileSizeInBytes / 1024;
    final fileSizeInMb = fileSizeInKb / 1024;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.normal),
        child: Column(
          spacing: Spacing.medium,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              spacing: Spacing.xSmall,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.type.name, style: textTheme.bodyLarge),
                Text(
                  data.date.toLocalString(AppConstants.localDateFormat),
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            Card(
              color: colorScheme.surfaceContainerLow,
              shape: Shapes.small.copyWith(side: BorderSide(color: colorScheme.outline)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(data.file.name),
                    Text(
                      fileSizeInKb >= 1024
                          ? '${fileSizeInMb.toStringAsFixed(2)} MB'
                          : '${fileSizeInKb.toStringAsFixed(2)} KB',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
