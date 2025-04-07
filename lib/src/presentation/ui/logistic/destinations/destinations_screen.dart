import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/destination_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/presentation/ui/logistic/destinations/logic/destination_bloc.dart';
import 'package:melegush/src/presentation/ui/logistic/destinations/logic/destination_event.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

class LogisticDestinationsScreen extends StatelessWidget {
  const LogisticDestinationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticsDestinationBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticDestinationFetch());
      },
      child: const _LogisticDestinationsView(),
    );
  }
}

class _LogisticDestinationsView extends StatelessWidget {
  const _LogisticDestinationsView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticsDestinationBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticDestinationContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticDestinationContentView extends StatefulWidget {
  const _LogisticDestinationContentView();

  @override
  State<_LogisticDestinationContentView> createState() => _LogisticDestinationContentViewState();
}

class _LogisticDestinationContentViewState extends State<_LogisticDestinationContentView> {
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
    final data = context.select<LogisticsDestinationBloc, List<LogisticDestinationData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticsDestinationBloc, bool>((bloc) => bloc.state.loading);
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.destinationsScreenTitle),
          trailing: ElevatedButton.icon(
            style: ElevatedButtonSecondaryStyle(context, visualDensity: VisualDensity.comfortable, expanded: false),
            onPressed: () => context.push('/logistic/destination/create'),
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
                        (value) => context.read<LogisticsDestinationBloc>().add(
                          LogisticDestinationSearchQueryChanged(query: value),
                        ),
                    onSearch:
                        (value) => context.read<LogisticsDestinationBloc>().add(
                          LogisticDestinationSearchQueryChanged(query: value),
                        ),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticsDestinationBloc>().add(
                        const LogisticDestinationSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Country'),
                      const PaginationDataColumn(label: 'City'),
                      const PaginationDataColumn(label: 'Icon'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].country.byLocale(languageCode)),
                          PaginationDataCell(label: data[index].city.byLocale(languageCode)),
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
                                      '/logistic/destination/view/${data[index].id}',
                                      extra: {'destinationData': data[index]},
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

class _LogisticDestinationEmptyView extends StatelessWidget {
  const _LogisticDestinationEmptyView();

  @override
  Widget build(BuildContext context) {
    final bool loading = context.select<LogisticsDestinationBloc, bool>((bloc) => bloc.state.loading);
    if (loading) {
      return const Center(child: LoadingIndicator());
    }

    final error = context.select<LogisticsDestinationBloc, Object?>((bloc) => bloc.state.error);
    if (error != null) {}

    return const SizedBox.shrink();
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticsDestinationBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticsDestinationBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<LogisticsDestinationBloc>().add(LogisticsDestinationPageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<LogisticsDestinationBloc>().add(const LogisticsDestinationPreviousPage());
      },
      onNextPage: () {
        context.read<LogisticsDestinationBloc>().add(const LogisticsDestinationNextPage());
      },
    );
  }
}
