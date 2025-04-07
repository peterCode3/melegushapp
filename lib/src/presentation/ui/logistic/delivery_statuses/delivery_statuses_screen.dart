import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/delivery_status_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/presentation/ui/logistic/delivery_statuses/logic/delivery_statuses_bloc.dart';
import 'package:melegush/src/presentation/ui/logistic/delivery_statuses/logic/delivery_statuses_event.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class LogisticDeliveryStatusesScreen extends StatelessWidget {
  const LogisticDeliveryStatusesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticDeliveryStatusBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticDeliveryStatusFetch());
      },
      child: const _LogisticDeliveryStatusView(),
    );
  }
}

class _LogisticDeliveryStatusView extends StatelessWidget {
  const _LogisticDeliveryStatusView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticDeliveryStatusBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticDeliveryStatusContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticDeliveryStatusContentView extends StatefulWidget {
  const _LogisticDeliveryStatusContentView();

  @override
  State<_LogisticDeliveryStatusContentView> createState() => _LogisticDeliveryStatusContentViewState();
}

class _LogisticDeliveryStatusContentViewState extends State<_LogisticDeliveryStatusContentView> {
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
    final data = context.select<LogisticDeliveryStatusBloc, List<LogisticDeliveryStatusData>>(
      (bloc) => bloc.state.data,
    );
    final loading = context.select<LogisticDeliveryStatusBloc, bool>((bloc) => bloc.state.loading);
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.deliveryStatusScreenTitle),
          trailing: ElevatedButton.icon(
            style: ElevatedButtonSecondaryStyle(context, visualDensity: VisualDensity.comfortable, expanded: false),
            onPressed: () => context.push('/logistic/delivery-status/create'),
            icon: const SvgIcon(SvgIcons.add),
            label: const Text('Add'),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.all(Spacing.medium),
              child: Column(
                spacing: Spacing.medium,
                children: [
                  SearchInputField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    hintText: 'Search',
                    onChanged:
                        (value) => context.read<LogisticDeliveryStatusBloc>().add(
                          LogisticDeliveryStatusSearchQueryChanged(query: value),
                        ),
                    onSearch:
                        (value) => context.read<LogisticDeliveryStatusBloc>().add(
                          LogisticDeliveryStatusSearchQueryChanged(query: value),
                        ),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticDeliveryStatusBloc>().add(
                        const LogisticDeliveryStatusSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Name'),
                      const PaginationDataColumn(label: 'Icon'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].name.byLocale(languageCode)),
                          PaginationDataCell(
                            child: Builder(
                              builder: (context) {
                                final fileUrl = data[index].icon?.file;

                                if (fileUrl == null) {
                                  return const Text('-');
                                }

                                if (fileUrl.endsWith('svg')) {
                                  return SvgPicture.network(fileUrl, fit: BoxFit.cover, height: 32);
                                }

                                return NetworkImageBuilder(
                                  imageUrl: fileUrl,
                                  fit: BoxFit.cover,
                                  height: 32,
                                  placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                                );
                              },
                            ),
                          ),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.onPrimaryContainer,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    context.push(
                                      '/logistic/delivery-status/view/${data[index].id}',
                                      extra: {'deliveryStatusData': data[index]},
                                    );
                                  },
                                  icon: const SvgIcon(SvgIcons.eye),
                                ),
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.secondary,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {},
                                  icon: const SvgIcon(SvgIcons.edit),
                                ),
                                IconButton(
                                  style: IconButton.styleFrom(
                                    foregroundColor: colorScheme.error,
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {},
                                  icon: const SvgIcon(SvgIcons.delete),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                    loading: loading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LogisticDeliveryStatusEmptyView extends StatelessWidget {
  const _LogisticDeliveryStatusEmptyView();

  @override
  Widget build(BuildContext context) {
    final bool loading = context.select<LogisticDeliveryStatusBloc, bool>((bloc) => bloc.state.loading);
    if (loading) {
      return const Center(child: LoadingIndicator());
    }

    final error = context.select<LogisticDeliveryStatusBloc, Object?>((bloc) => bloc.state.error);
    if (error != null) {}

    return const SizedBox.shrink();
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticDeliveryStatusBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticDeliveryStatusBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<LogisticDeliveryStatusBloc>().add(LogisticsDeliveryStatusPageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<LogisticDeliveryStatusBloc>().add(const LogisticsDeliveryStatusPreviousPage());
      },
      onNextPage: () {
        context.read<LogisticDeliveryStatusBloc>().add(const LogisticsDeliveryStatusNextPage());
      },
    );
  }
}
