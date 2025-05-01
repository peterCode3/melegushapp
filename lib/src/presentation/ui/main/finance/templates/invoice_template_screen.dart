import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/finance_invoice_template_bloc.dart';
import 'logic/finance_invoice_template_event.dart';

class FinanceInvoiceTemplateScreen extends StatelessWidget {
  const FinanceInvoiceTemplateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceInvoiceTemplateBloc(
          financeRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        )..add(const FinanceInvoiceTemplateFetch());
      },
      child: const _FinanceInvoiceTemplateView(),
    );
  }
}

class _FinanceInvoiceTemplateView extends StatelessWidget {
  const _FinanceInvoiceTemplateView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<FinanceInvoiceTemplateBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(),
      body: const FinanceInvoiceTemplateContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class FinanceInvoiceTemplateContentView extends StatefulWidget {
  const FinanceInvoiceTemplateContentView({super.key});

  @override
  State<FinanceInvoiceTemplateContentView> createState() => FinanceInvoiceTemplateContentViewState();
}

class FinanceInvoiceTemplateContentViewState extends State<FinanceInvoiceTemplateContentView> {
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
      context.read<FinanceInvoiceTemplateBloc>().add(FinanceInvoiceTemplateDelete(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.select<FinanceInvoiceTemplateBloc, List<FinanceInvoiceTemplateData>>(
      (bloc) => bloc.state.data,
    );
    final loading = context.select<FinanceInvoiceTemplateBloc, bool>((bloc) => bloc.state.loading);
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
          titleTextStyle: textTheme.titleLarge,
          title: Text(localizations.templatesScreenTitle),
          trailing:
              hasPermission(UserPermissionConstants.addFinanceCustomerInvoicesTemplate)
                  ? AddButton(
                    onPressed: () async {
                      final result = await context.push<bool>('/finance/customer-invoice/detail-template/create');
                      if ((result ?? false) && context.mounted) {
                        context.read<FinanceInvoiceTemplateBloc>().add(
                          const FinanceInvoiceTemplatePageChanged(page: 1),
                        );
                      }
                    },
                  )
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
                    onChanged: (value) {
                      context.read<FinanceInvoiceTemplateBloc>().add(
                        FinanceInvoiceTemplateSearchQueryChanged(query: value),
                      );
                    },
                    onSearch: (value) {
                      context.read<FinanceInvoiceTemplateBloc>().add(
                        FinanceInvoiceTemplateSearchQueryChanged(query: value),
                      );
                    },
                    onClear: () {
                      _searchController.clear();
                      _searchFocusNode.unfocus();
                      context.read<FinanceInvoiceTemplateBloc>().add(
                        const FinanceInvoiceTemplateSearchQueryChanged(query: ' '),
                      );
                    },
                  ),
                  PaginationDataTable(
                    columns: [
                      PaginationDataColumn(label: localizations.idColumnLabel),
                      PaginationDataColumn(label: localizations.nameColumnLabel),
                      PaginationDataColumn(label: localizations.actionsColumnLabel),
                    ],
                    rows: List.generate(data.length, (index) {
                      return PaginationDataRow(
                        children: [
                          PaginationDataCell(child: Text(data[index].id.toString())),
                          PaginationDataCell(label: data[index].name),
                          PaginationDataCell(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hasPermission(UserPermissionConstants.editFinanceCustomerInvoicesTemplate))
                                  EditIconButton(
                                    onPressed: () async {
                                      final result = await context.push<bool>(
                                        '/finance/customer-invoice/detail-template/edit/${data[index].id}',
                                        extra: {'template': data[index]},
                                      );
                                      if ((result ?? false) && context.mounted) {
                                        context.read<FinanceInvoiceTemplateBloc>().add(
                                          const FinanceInvoiceTemplatePageChanged(page: 1),
                                        );
                                      }
                                    },
                                  ),
                                if (hasPermission(UserPermissionConstants.deleteFinanceCustomerInvoicesTemplate))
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
    final metadata = context.select<FinanceInvoiceTemplateBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<FinanceInvoiceTemplateBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<FinanceInvoiceTemplateBloc>().add(FinanceInvoiceTemplatePageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<FinanceInvoiceTemplateBloc>().add(const FinanceInvoiceTemplatePreviousPage());
      },
      onNextPage: () {
        context.read<FinanceInvoiceTemplateBloc>().add(const FinanceInvoiceTemplateNextPage());
      },
    );
  }
}
