import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/pagination/pagination_event.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/my_invoices_list_bloc.dart';

class FinanceMyInvoicesListScreen extends StatelessWidget {
  const FinanceMyInvoicesListScreen({super.key, required this.status});

  final InvoiceStatus status;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceMyInvoicesListBloc(status: status, financeRepository: RepositoryProvider.of(context))
          ..add(const PaginationListFetch());
      },
      child: const _FinanceMyInvoicesListView(),
    );
  }
}

class _FinanceMyInvoicesListView extends StatelessWidget {
  const _FinanceMyInvoicesListView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.myInvoicesScreenTitle)),
      body: const _FinanceMyInvoicesListContentView(),
    );
  }
}

class _FinanceMyInvoicesListContentView extends StatefulWidget {
  const _FinanceMyInvoicesListContentView();

  @override
  State<_FinanceMyInvoicesListContentView> createState() => _FinanceMyInvoicesListContentViewState();
}

class _FinanceMyInvoicesListContentViewState extends State<_FinanceMyInvoicesListContentView> {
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
    final data = context.select<FinanceMyInvoicesListBloc, List<PartialFinanceInvoiceData>>((bloc) => bloc.state.data);
    final loading = context.select<FinanceMyInvoicesListBloc, bool>((bloc) => bloc.state.loading);

    return RefreshIndicator(
      onRefresh: () async => context.read<FinanceMyInvoicesListBloc>().add(const PaginationListRefresh()),
      child: LoadMoreListener(
        onScrollToEnd: () => context.read<FinanceMyInvoicesListBloc>().add(const PaginationListLoadMore()),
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
                    context.read<FinanceMyInvoicesListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onSearch: (value) {
                    context.read<FinanceMyInvoicesListBloc>().add(PaginationListSearchQueryChanged(query: value));
                  },
                  onClear: () {
                    _searchController.clear();
                    _searchFocusNode.unfocus();
                    context.read<FinanceMyInvoicesListBloc>().add(const PaginationListSearchQueryChanged(query: ''));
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
                    final invoiceData = data[index];
                    return _MyInvoiceItemView(data: invoiceData);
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

class _MyInvoiceItemView extends StatelessWidget {
  const _MyInvoiceItemView({required this.data});

  final PartialFinanceInvoiceData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final localizations = context.localizations;

    final statusLabel = switch (data.status) {
      InvoiceStatus.unpaid => localizations.unpaidStatusLabel,
      InvoiceStatus.paid => localizations.paidStatusLabel,
      InvoiceStatus.partiallyPaid => localizations.partiallyPaidStatusLabel,
    };

    final effectiveStatusColor = switch (data.status) {
      InvoiceStatus.unpaid => statusColor.pending,
      InvoiceStatus.paid => statusColor.success,
      InvoiceStatus.partiallyPaid => statusColor.inProgress,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/customer/finance/invoices/pdf/${data.id}'),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Spacing.medium,
            children: [
              Row(
                spacing: Spacing.small,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      spacing: Spacing.xSmall,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${localizations.idColumnLabel}: ${data.id}',
                          style: textTheme.bodySmall?.copyWith(fontFeatures: [const FontFeature.tabularFigures()]),
                        ),
                        Text(data.name, style: textTheme.titleMedium?.copyWith(color: colorScheme.primary)),
                      ],
                    ),
                  ),
                  Material(
                    shape: const StadiumBorder(),
                    color: Color.alphaBlend(effectiveStatusColor.withAlpha(50), colorScheme.surfaceContainerLowest),
                    textStyle: textTheme.labelMedium,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                      child: Text(statusLabel, style: TextStyle(color: effectiveStatusColor)),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: Spacing.small,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Wrap(
                      spacing: Spacing.medium,
                      runSpacing: Spacing.medium,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: ShapeBorderRadius.small,
                            border: Border.all(color: colorScheme.outline),
                          ),
                          padding: const EdgeInsets.all(Spacing.small),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: Spacing.xSmall,
                            children: [
                              SvgIcon(SvgIcons.calendar, size: 16, color: colorScheme.onSurfaceVariant),
                              Text(
                                data.datetime.toLocalString(AppConstants.localDateFormat),
                                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: ShapeBorderRadius.small,
                            border: Border.all(color: colorScheme.outline),
                          ),
                          padding: const EdgeInsets.all(Spacing.small),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: Spacing.xSmall,
                            children: [
                              SvgIcon(SvgIcons.clock, size: 16, color: colorScheme.onSurfaceVariant),
                              Text(
                                data.datetime.toLocalString(AppConstants.localTimeFormat),
                                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SvgIcon(SvgIcons.download, color: colorScheme.onPrimaryContainer),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
