import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/manage_invoice_template_cubit.dart';
import 'logic/manage_invoice_template_state.dart';

class ManageFinanceInvoiceTemplateScreen extends StatelessWidget {
  const ManageFinanceInvoiceTemplateScreen({super.key, this.id, this.data});

  final int? id;
  final FinanceInvoiceTemplateData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageFinanceInvoiceTemplateState state) async {
    if (state.status case ProgressStatusSuccess<FinanceInvoiceTemplateData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.templateUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.templateCreatedSuccessMessage);
      }
      context.navigator.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageFinanceInvoiceTemplateCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          financeRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<ManageFinanceInvoiceTemplateCubit, ManageFinanceInvoiceTemplateState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageFinanceInvoiceTemplateView(),
      ),
    );
  }
}

class _ManageFinanceInvoiceTemplateView extends StatelessWidget {
  const _ManageFinanceInvoiceTemplateView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final bool isEdit = context.select<ManageFinanceInvoiceTemplateCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(isEdit ? localizations.editTemplateScreenTitle : localizations.newTemplateScreenTitle),
      ),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageFinanceInvoiceTemplateCubit, ManageFinanceInvoiceTemplateState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageFinanceInvoiceTemplateCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageFinanceInvoiceTemplateForm(),
    );
  }
}

class _ManageFinanceInvoiceTemplateForm extends StatefulWidget {
  const _ManageFinanceInvoiceTemplateForm();

  @override
  State<_ManageFinanceInvoiceTemplateForm> createState() => _ManageFinanceInvoiceTemplateFormState();
}

class _ManageFinanceInvoiceTemplateFormState extends State<_ManageFinanceInvoiceTemplateForm> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageFinanceInvoiceTemplateCubit>().state;
    _nameController = TextEditingController(text: state.nameInput.value);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: CompatConstrainedBox(
          child: Column(
            spacing: Spacing.medium,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.normal),
                  child: Column(
                    spacing: Spacing.normal,
                    children: [
                      BlocSelector<
                        ManageFinanceInvoiceTemplateCubit,
                        ManageFinanceInvoiceTemplateState,
                        TemplateNameInput
                      >(
                        selector: (state) => state.nameInput,
                        builder: (context, nameInput) {
                          return TextFormField(
                            controller: _nameController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            onChanged:
                                (value) => context.read<ManageFinanceInvoiceTemplateCubit>().onNameChanged(value),
                            decoration: InputDecoration(
                              labelText: localizations.templateNameFieldLabel,
                              hintText: localizations.templateNameFieldHint,
                              errorText: switch (nameInput.displayError) {
                                TemplateNameInputError.required => localizations.errorTemplateNameRequired,
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    ListTile(title: Text(localizations.itemsTitle)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.normal),
                      child: Builder(
                        builder: (context) {
                          final items = context.select<ManageFinanceInvoiceTemplateCubit, List<TemplateItemInputData>>(
                            (cubit) => cubit.state.items,
                          );

                          return Column(
                            spacing: Spacing.normal,
                            children: List.generate(items.length, (index) {
                              return _TemplateItemView(index: index, itemNameInput: items[index].itemNameInput);
                            }),
                          );
                        },
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => context.read<ManageFinanceInvoiceTemplateCubit>().onAddItem(),
                      icon: const SvgIcon(SvgIcons.add),
                      label: Text(localizations.addButtonLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateItemView extends StatefulWidget {
  const _TemplateItemView({required this.index, required this.itemNameInput});

  final int index;
  final TemplateItemNameInput itemNameInput;

  @override
  State<_TemplateItemView> createState() => _TemplateItemViewState();
}

class _TemplateItemViewState extends State<_TemplateItemView> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.itemNameInput.value);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Row(
      spacing: Spacing.small,
      children: [
        Expanded(
          child: TextFormField(
            controller: _nameController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            onChanged: (value) {
              context.read<ManageFinanceInvoiceTemplateCubit>().onItemNameChanged(widget.index, value);
            },
            decoration: InputDecoration(
              labelText: localizations.descriptionFieldLabel,
              hintText: localizations.descriptionFieldHint,
              errorText: switch (widget.itemNameInput.displayError) {
                TemplateItemNameInputError.required => localizations.errorDescriptionRequired,
                null => null,
              },
            ),
          ),
        ),
        DeleteIconButton(onPressed: () => context.read<ManageFinanceInvoiceTemplateCubit>().onRemoveItem(widget.index)),
      ],
    );
  }
}
