import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/vehicles_bloc.dart';
import 'logic/vehicles_event.dart';

class LogisticVehiclesScreen extends StatelessWidget {
  const LogisticVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticVehiclesBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticVehiclesFetch());
      },
      child: const _LogisticVehiclesView(),
    );
  }
}

class _LogisticVehiclesView extends StatelessWidget {
  const _LogisticVehiclesView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticVehiclesBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticVehiclesContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticVehiclesContentView extends StatefulWidget {
  const _LogisticVehiclesContentView();

  @override
  State<_LogisticVehiclesContentView> createState() => _LogisticVehiclesContentViewState();
}

class _LogisticVehiclesContentViewState extends State<_LogisticVehiclesContentView> {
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
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final data = context.select<LogisticVehiclesBloc, List<LogisticVehicleData>>((bloc) => bloc.state.data);
    final loading = context.select<LogisticVehiclesBloc, bool>((bloc) => bloc.state.loading);
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.vehiclesScreenTitle),
          trailing: ElevatedButton.icon(
            style: ElevatedButtonSecondaryStyle(context, visualDensity: VisualDensity.comfortable, expanded: false),
            onPressed: () => context.push('/logistic/vehicle/create'),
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
                        (value) =>
                            context.read<LogisticVehiclesBloc>().add(LogisticVehicleSearchQueryChanged(query: value)),
                    onSearch:
                        (value) =>
                            context.read<LogisticVehiclesBloc>().add(LogisticVehicleSearchQueryChanged(query: value)),
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<LogisticVehiclesBloc>().add(const LogisticVehicleSearchQueryChanged(query: ' '));
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      const PaginationDataColumn(label: 'Id'),
                      const PaginationDataColumn(label: 'Vehicle Make'),
                      const PaginationDataColumn(label: 'VIN', hasCopyOption: true),
                      const PaginationDataColumn(label: 'Delivery Destinations', maxWidth: 120),
                      const PaginationDataColumn(label: 'Customer', maxWidth: 120),
                      const PaginationDataColumn(label: 'Status'),
                      const PaginationDataColumn(label: 'Actions'),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString(), style: textTheme.titleSmall)),
                          PaginationDataCell(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(data[index].manufacturer),
                                if (data[index].characteristics?.color != null)
                                  Text('${data[index].characteristics?.color}, ${data[index].characteristics?.year}'),
                              ],
                            ),
                          ),
                          PaginationDataCell(child: Text(data[index].vin)),
                          if (data[index].destination != null)
                            PaginationDataCell(
                              label:
                                  '${data[index].destination!.country.byLocale(languageCode)}, ${data[index].destination!.city.byLocale(languageCode)}',
                            )
                          else
                            const PaginationDataCell(label: '-'),
                          PaginationDataCell(label: data[index].customer?.fullName),
                          PaginationDataCell(label: data[index].status?.status?.name.byLocale(languageCode)),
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
                                      '/logistic/vehicle/view/${data[index].id}',
                                      extra: {'vehicleData': data[index]},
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

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticVehiclesBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticVehiclesBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) => context.read<LogisticVehiclesBloc>().add(LogisticVehiclesPageChanged(page: page)),
      onPreviousPage: () => context.read<LogisticVehiclesBloc>().add(const LogisticVehiclesPreviousPage()),
      onNextPage: () => context.read<LogisticVehiclesBloc>().add(const LogisticVehiclesNextPage()),
    );
  }
}
