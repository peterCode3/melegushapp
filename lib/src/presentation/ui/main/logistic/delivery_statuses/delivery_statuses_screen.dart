import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/delivery_status_type_helper.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/delivery_statuses_bloc.dart';
import 'logic/delivery_statuses_event.dart';

class LogisticDeliveryStatusesScreen extends StatelessWidget {
  const LogisticDeliveryStatusesScreen({super.key});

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

  Future<void> _delete(BuildContext context, int id) async {
    final result = await showCommonBottomSheet<bool>(
      context: context,
      isScrollControlled: false,
      builder: (context) => const DeleteSheet(),
    );
    if ((result ?? false) && context.mounted) {
      context.read<LogisticDeliveryStatusBloc>().add(LogisticDeliveryStatusDeleted(id));
    }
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

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.deliveryStatusScreenTitle),
          trailing:
              hasPermission(UserPermissionConstants.addLogisticDeliveryStatus)
                  ? AddButton(onPressed: () => context.push('/logistic/delivery-status/create'))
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
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.nameColumnLabel),
                      PaginationDataColumn(label: localizations.statusTypeColumnLabel),
                      PaginationDataColumn(label: localizations.iconColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].name.byLocale(languageCode)),
                          PaginationDataCell(
                            label:
                                data[index].statusType == null
                                    ? null
                                    : DeliveryStatusTypeWrapper(data[index].statusType!).getLabel(context),
                          ),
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
                                      '/logistic/delivery-status/view/${data[index].id}',
                                      extra: {'deliveryStatus': data[index]},
                                    );
                                  },
                                ),
                                if (hasPermission(UserPermissionConstants.editLogisticDeliveryStatus))
                                  EditIconButton(
                                    onPressed: () {
                                      context.push(
                                        '/logistic/delivery-status/edit/${data[index].id}',
                                        extra: {'deliveryStatus': data[index]},
                                      );
                                    },
                                  ),
                                if (hasPermission(UserPermissionConstants.deleteLogisticDeliveryStatus))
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
