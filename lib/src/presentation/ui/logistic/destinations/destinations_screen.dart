import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/ui/logistic/destinations/logic/destination_bloc.dart';
import 'package:melegush/src/presentation/ui/logistic/destinations/logic/destination_event.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';

class LogisticDestinationsScreen extends StatelessWidget {
  const LogisticDestinationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticDestinationBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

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

  Future<void> _delete(BuildContext context, int id) async {
    final result = await showCommonBottomSheet<bool>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const DeleteSheet(),
    );
    if ((result ?? false) && context.mounted) {
      context.read<LogisticDestinationBloc>().add(LogisticDestinationDeleted(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.select<LogisticDestinationBloc, List<LogisticDestinationData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticDestinationBloc, bool>((bloc) => bloc.state.loading);
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    final userPermissions = context.select<UserProfileBloc, List<String>>((bloc) => bloc.state.data?.permissions ?? []);
    final isSuperUser = context.select<UserProfileBloc, bool>((bloc) => bloc.state.data?.isSuperuser ?? false);

    bool hasPermission(String permissionName) {
      if (isSuperUser) return true;
      final permissionRegex = RegExp(permissionName, caseSensitive: false);
      return userPermissions.any(permissionRegex.hasMatch);
    }

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.destinationsScreenTitle),
          trailing:
              hasPermission('logistic.add_deliverydestination')
                  ? AddButton(onPressed: () => context.push('/logistic/destination/create'))
                  : null,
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
                    hintText: localizations.searchFieldHint,
                    onChanged:
                        (value) => context.read<LogisticDestinationBloc>().add(
                          LogisticDestinationSearchQueryChanged(query: value),
                        ),
                    onSearch:
                        (value) => context.read<LogisticDestinationBloc>().add(
                          LogisticDestinationSearchQueryChanged(query: value),
                        ),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticDestinationBloc>().add(
                        const LogisticDestinationSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.countryColumnLabel),
                      PaginationDataColumn(label: localizations.cityColumnLabel),
                      PaginationDataColumn(label: localizations.iconColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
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
                                ViewIconButton(
                                  onPressed: () {
                                    context.push(
                                      '/logistic/destination/view/${data[index].id}',
                                      extra: {'destination': data[index]},
                                    );
                                  },
                                ),
                                if (hasPermission('logistic.change_deliverydestination'))
                                  EditIconButton(
                                    onPressed: () {
                                      context.push(
                                        '/logistic/destination/edit/${data[index].id}',
                                        extra: {'destination': data[index]},
                                      );
                                    },
                                  ),
                                if (hasPermission('logistic.delete_deliverydestination'))
                                  DeleteIconButton(onPressed: () => _delete(context, data[index].id)),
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

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticDestinationBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticDestinationBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<LogisticDestinationBloc>().add(LogisticsDestinationPageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<LogisticDestinationBloc>().add(const LogisticsDestinationPreviousPage());
      },
      onNextPage: () {
        context.read<LogisticDestinationBloc>().add(const LogisticsDestinationNextPage());
      },
    );
  }
}
