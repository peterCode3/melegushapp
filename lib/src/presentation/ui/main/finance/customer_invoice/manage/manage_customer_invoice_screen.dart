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

import '../logic/customer_invoice_bloc.dart';
import '../logic/customer_invoice_event.dart';
import 'logic/manage_customer_invoice_cubit.dart';
import 'logic/manage_customer_invoice_state.dart';

class ManageFinanceCustomerInvoiceScreen extends StatelessWidget {
  const ManageFinanceCustomerInvoiceScreen({super.key, this.id, this.data});

  final int? id;
  final FinanceInvoiceData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageFinanceCustomerInvoiceState state) async {
    if (state.status case ProgressStatusSuccess<bool>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.invoiceUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.invoiceCreatedSuccessMessage);
      }
      context.read<FinanceCustomerInvoiceBloc>().add(const FinancesCustomerInvoicePageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageFinanceCustomerInvoiceCubit(
          id: id,
          invoiceData: data,
          loadingHandler: LoadingDialogHandler(context: context),
          financeRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<ManageFinanceCustomerInvoiceCubit, ManageFinanceCustomerInvoiceState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageFinanceCustomerInvoiceView(),
      ),
    );
  }
}

class _ManageFinanceCustomerInvoiceView extends StatelessWidget {
  const _ManageFinanceCustomerInvoiceView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final isEdit = context.select<ManageFinanceCustomerInvoiceCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(
          isEdit ? localizations.editCustomerInvoiceScreenTitle : localizations.newCustomerInvoiceScreenTitle,
        ),
      ),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageFinanceCustomerInvoiceCubit, ManageFinanceCustomerInvoiceState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageFinanceCustomerInvoiceCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageFinanceCustomerInvoiceForm(),
    );
  }
}

class _ManageFinanceCustomerInvoiceForm extends StatefulWidget {
  const _ManageFinanceCustomerInvoiceForm();

  @override
  State<_ManageFinanceCustomerInvoiceForm> createState() => _ManageFinanceCustomerInvoiceFormState();
}

class _ManageFinanceCustomerInvoiceFormState extends State<_ManageFinanceCustomerInvoiceForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _dateTimeController;
  late final TextEditingController _headerController;
  late final TextEditingController _footerController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageFinanceCustomerInvoiceCubit>().state;
    _nameController = TextEditingController(text: state.nameInput.value);
    _dateTimeController = TextEditingController(
      text: state.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat),
    );
    _headerController = TextEditingController(text: state.headerInput.value);
    _footerController = TextEditingController(text: state.footerInput.value);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateTimeController.dispose();
    _headerController.dispose();
    _footerController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateAndTime() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365));
    final lastDate = now.add(const Duration(days: 365));
    final selectedDate = context.read<ManageFinanceCustomerInvoiceCubit>().state.dateTimeInput.value;
    final dateResult = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (dateResult == null || !mounted) return;

    final timeResult = await showTimePicker(
      context: context,
      initialTime: selectedDate == null ? TimeOfDay.now() : TimeOfDay.fromDateTime(selectedDate),
    );
    if (timeResult == null || !mounted) return;

    final result = dateResult.copyWith(hour: timeResult.hour, minute: timeResult.minute);
    context.read<ManageFinanceCustomerInvoiceCubit>().onDateTimeChanged(result);
    _dateTimeController.text = result.toLocalString(AppConstants.localDateTimeFormat);
  }

  void _onFormDataUpdated(BuildContext context, ManageFinanceCustomerInvoiceState state) {
    _nameController.text = state.nameInput.value;
    _dateTimeController.text = state.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat) ?? '';
    _headerController.text = state.headerInput.value;
    _footerController.text = state.footerInput.value;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return BlocListener<ManageFinanceCustomerInvoiceCubit, ManageFinanceCustomerInvoiceState>(
      listenWhen: (previous, current) => previous.formData.data != current.formData.data,
      listener: _onFormDataUpdated,
      child: SingleChildScrollView(
        child: SafeArea(
          minimum: const EdgeInsets.all(Spacing.medium),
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
                        ManageFinanceCustomerInvoiceCubit,
                        ManageFinanceCustomerInvoiceState,
                        InvoiceNameInput
                      >(
                        selector: (state) => state.nameInput,
                        builder: (context, nameInput) {
                          return TextFormField(
                            controller: _nameController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            onChanged:
                                (value) => context.read<ManageFinanceCustomerInvoiceCubit>().onNameChanged(value),
                            decoration: InputDecoration(
                              labelText: localizations.nameFieldLabel,
                              hintText: localizations.nameFieldHint,
                              errorText: switch (nameInput.displayError) {
                                InvoiceNameInputError.required => localizations.errorNameRequired,
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      Builder(
                        builder: (context) {
                          final customers = context.select<ManageFinanceCustomerInvoiceCubit, List<CustomerData>>(
                            (cubit) => cubit.state.formData.data?.customer ?? [],
                          );
                          final customerInput = context.select<ManageFinanceCustomerInvoiceCubit, InvoiceCustomerInput>(
                            (cubit) => cubit.state.customerInput,
                          );

                          return DropdownButtonFormField<int>(
                            value: customers.isEmpty ? null : customerInput.value,
                            items: List.generate(customers.length, (index) {
                              final customer = customers[index];
                              return DropdownMenuItem(
                                value: customer.id,
                                child: Text(customer.fullName, softWrap: false, overflow: TextOverflow.fade),
                              );
                            }),
                            isExpanded: true,
                            onChanged:
                                (value) => context.read<ManageFinanceCustomerInvoiceCubit>().onCustomerChanged(value),
                            decoration: InputDecoration(
                              hintText: localizations.selectCustomerFieldHint,
                              labelText: localizations.customerFieldLabel,
                              errorText: switch (customerInput.displayError) {
                                InvoiceCustomerInputError.required => localizations.errorCustomerRequired,
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      BlocSelector<
                        ManageFinanceCustomerInvoiceCubit,
                        ManageFinanceCustomerInvoiceState,
                        InvoiceDateTimeInput
                      >(
                        selector: (state) => state.dateTimeInput,
                        builder: (context, dateTimeInput) {
                          return TextFormField(
                            controller: _dateTimeController,
                            readOnly: true,
                            onTap: _chooseDateAndTime,
                            decoration: InputDecoration(
                              hintText: localizations.dateTimeFieldHint,
                              labelText: localizations.dateAndTimeFieldLabel,
                              errorText: switch (dateTimeInput.displayError) {
                                InvoiceDateTimeInputError.required => localizations.errorDateAndTimeRequired,
                                null => null,
                              },
                              suffixIcon: IconButton(
                                onPressed: _chooseDateAndTime,
                                icon: const SvgIcon(SvgIcons.calendar),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.normal),
                  child: Column(
                    spacing: Spacing.normal,
                    children: [
                      BlocSelector<
                        ManageFinanceCustomerInvoiceCubit,
                        ManageFinanceCustomerInvoiceState,
                        InvoiceHeaderInput
                      >(
                        selector: (state) => state.headerInput,
                        builder: (context, headerInput) {
                          return TextFormField(
                            controller: _headerController,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            minLines: 3,
                            maxLines: 5,
                            onChanged:
                                (value) => context.read<ManageFinanceCustomerInvoiceCubit>().onHeaderChanged(value),
                            decoration: InputDecoration(
                              labelText: localizations.invoiceHeaderFieldLabel,
                              hintText: localizations.invoiceHeaderFieldHint,
                              errorText: switch (headerInput.displayError) {
                                InvoiceHeaderInputError.required => localizations.errorInvoiceHeaderRequired,
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      BlocSelector<
                        ManageFinanceCustomerInvoiceCubit,
                        ManageFinanceCustomerInvoiceState,
                        InvoiceFooterInput
                      >(
                        selector: (state) => state.footerInput,
                        builder: (context, footerInput) {
                          return TextFormField(
                            controller: _footerController,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            minLines: 3,
                            maxLines: 5,
                            onChanged:
                                (value) => context.read<ManageFinanceCustomerInvoiceCubit>().onFooterChanged(value),
                            decoration: InputDecoration(
                              labelText: localizations.invoiceFooterFieldLabel,
                              hintText: localizations.invoiceFooterFieldHint,
                              errorText: switch (footerInput.displayError) {
                                InvoiceFooterInputError.required => localizations.errorInvoiceFooterRequired,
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
              const Card(child: _InvoiceDetailsView()),
              const Card(child: _InvoicePaymentsView()),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceDetailsView extends StatelessWidget {
  const _InvoiceDetailsView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    final details = context.select<ManageFinanceCustomerInvoiceCubit, List<InvoiceDetailsInputData>>(
      (cubit) => cubit.state.details,
    );

    return Column(
      children: [
        ListTile(
          title: Text(localizations.detailsTitle),
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.normal),
          trailing: Builder(
            builder: (context) {
              final templates = context.select<ManageFinanceCustomerInvoiceCubit, List<FinanceInvoiceTemplateData>>(
                (value) => value.state.formData.data?.detailTemplates ?? [],
              );
              if (templates.isEmpty) {
                return const SizedBox.shrink();
              }

              return Material(
                color: colorScheme.primary,
                shape: Shapes.small,
                child: PopupMenuButton(
                  itemBuilder: (context) {
                    return List.generate(templates.length, (index) {
                      final template = templates[index];
                      return PopupMenuItem(value: template.id, child: Text(template.name));
                    });
                  },
                  onSelected: (value) {
                    context.read<ManageFinanceCustomerInvoiceCubit>().onDetailsTemplateApplied(value);
                  },
                  clipBehavior: Clip.antiAlias,
                  borderRadius: ShapeBorderRadius.small,
                  color: colorScheme.surfaceContainerHighest,
                  padding: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.medium),
                    child: Text(
                      localizations.templateButtonLabel,
                      style: textTheme.labelMedium?.copyWith(color: colorScheme.onPrimary),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: details.length,
          separatorBuilder: (context, index) {
            return Divider(
              color: context.colorScheme.outlineVariant,
              indent: Spacing.normal,
              endIndent: Spacing.normal,
            );
          },
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.all(Spacing.normal),
              child: _InvoiceDetailForm(index: index, data: details[index]),
            );
          },
        ),
        TextButton.icon(
          onPressed: () => context.read<ManageFinanceCustomerInvoiceCubit>().addDetails(),
          icon: const SvgIcon(SvgIcons.add),
          label: Text(localizations.addButtonLabel),
        ),
      ],
    );
  }
}

class _InvoiceDetailForm extends StatefulWidget {
  const _InvoiceDetailForm({required this.index, required this.data});

  final int index;
  final InvoiceDetailsInputData data;

  @override
  State<_InvoiceDetailForm> createState() => _InvoiceDetailFormState();
}

class _InvoiceDetailFormState extends State<_InvoiceDetailForm> {
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.data.descriptionInput.value);
    _priceController = TextEditingController(text: widget.data.priceInput.value);
  }

  @override
  void didUpdateWidget(covariant _InvoiceDetailForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data.descriptionInput.value != _descriptionController.text) {
      _descriptionController.text = widget.data.descriptionInput.value;
    }
    if (widget.data.priceInput.value != _priceController.text) {
      _priceController.text = widget.data.priceInput.value;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;
    final primaryCurrency = context.select<ManageFinanceCustomerInvoiceCubit, String>(
      (cubit) => cubit.state.formData.data?.primaryCurrency.code ?? '',
    );

    return Column(
      spacing: Spacing.normal,
      children: [
        TextFormField(
          controller: _descriptionController,
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.text,
          onChanged: (value) {
            context.read<ManageFinanceCustomerInvoiceCubit>().onDetailsDescriptionChanged(widget.index, value);
          },
          decoration: InputDecoration(
            labelText: localizations.descriptionFieldLabel,
            hintText: localizations.descriptionFieldHint,
            errorText: switch (widget.data.descriptionInput.displayError) {
              InvoiceDescriptionInputError.required => localizations.errorDescriptionRequired,
              null => null,
            },
          ),
        ),
        Row(
          spacing: Spacing.small,
          children: [
            Expanded(
              child: TextFormField(
                controller: _priceController,
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) {
                  context.read<ManageFinanceCustomerInvoiceCubit>().onDetailsPriceChanged(widget.index, value);
                },
                decoration: InputDecoration(
                  labelText: localizations.amountFieldLabel,
                  prefixText: '$primaryCurrency ',
                  errorText: switch (widget.data.descriptionInput.displayError) {
                    InvoiceDescriptionInputError.required => localizations.errorAmountRequired,
                    null => null,
                  },
                ),
              ),
            ),
            DeleteIconButton(
              onPressed: () {
                context.read<ManageFinanceCustomerInvoiceCubit>().removeDetails(widget.index);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _InvoicePaymentsView extends StatelessWidget {
  const _InvoicePaymentsView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final payments = context.select<ManageFinanceCustomerInvoiceCubit, List<InvoicePaymentsInputData>>(
      (cubit) => cubit.state.payments,
    );

    return Column(
      children: [
        ListTile(
          title: Text(localizations.paymentsTitle),
          contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.normal),
          trailing: Builder(
            builder: (context) {
              final templates = context.select<ManageFinanceCustomerInvoiceCubit, List<FinanceInvoiceTemplateData>>(
                (value) => value.state.formData.data?.detailTemplates ?? [],
              );
              if (templates.isEmpty) {
                return const SizedBox.shrink();
              }

              return Material(
                color: colorScheme.primary,
                shape: Shapes.small,
                child: PopupMenuButton(
                  itemBuilder: (context) {
                    return List.generate(templates.length, (index) {
                      final template = templates[index];
                      return PopupMenuItem(value: template.id, child: Text(template.name));
                    });
                  },
                  onSelected: (value) {
                    context.read<ManageFinanceCustomerInvoiceCubit>().onPaymentsTemplateApplied(value);
                  },
                  clipBehavior: Clip.antiAlias,
                  borderRadius: ShapeBorderRadius.small,
                  color: colorScheme.surfaceContainerHighest,
                  padding: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.medium),
                    child: Text(
                      localizations.templateButtonLabel,
                      style: textTheme.labelMedium?.copyWith(color: colorScheme.onPrimary),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: payments.length,
          separatorBuilder: (context, index) {
            return Divider(
              color: context.colorScheme.outlineVariant,
              indent: Spacing.normal,
              endIndent: Spacing.normal,
            );
          },
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.all(Spacing.normal),
              child: _InvoicePaymentForm(index: index, data: payments[index]),
            );
          },
        ),
        TextButton.icon(
          onPressed: () => context.read<ManageFinanceCustomerInvoiceCubit>().addPayments(),
          icon: const SvgIcon(SvgIcons.add),
          label: Text(localizations.addButtonLabel),
        ),
      ],
    );
  }
}

class _InvoicePaymentForm extends StatefulWidget {
  const _InvoicePaymentForm({required this.index, required this.data});

  final int index;
  final InvoicePaymentsInputData data;

  @override
  State<_InvoicePaymentForm> createState() => _InvoicePaymentFormState();
}

class _InvoicePaymentFormState extends State<_InvoicePaymentForm> {
  late final TextEditingController _descriptionController;
  late final TextEditingController _dateTimeController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.data.descriptionInput.value);
    _dateTimeController = TextEditingController(
      text: widget.data.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat) ?? '',
    );
    _priceController = TextEditingController(text: widget.data.priceInput.value);
  }

  @override
  void didUpdateWidget(covariant _InvoicePaymentForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data.descriptionInput.value != _descriptionController.text) {
      _descriptionController.text = widget.data.descriptionInput.value;
    }
    if (widget.data.priceInput.value != _priceController.text) {
      _priceController.text = widget.data.priceInput.value;
    }
    if (widget.data.dateTimeInput.value != oldWidget.data.dateTimeInput.value) {
      _dateTimeController.text = widget.data.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat) ?? '';
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _dateTimeController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateAndTime() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365));
    final lastDate = now.add(const Duration(days: 365));
    final selectedDate = widget.data.dateTimeInput.value;
    final dateResult = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (dateResult == null || !mounted) return;

    final timeResult = await showTimePicker(
      context: context,
      initialTime: selectedDate == null ? TimeOfDay.now() : TimeOfDay.fromDateTime(selectedDate),
    );
    if (timeResult == null || !mounted) return;

    final result = dateResult.copyWith(hour: timeResult.hour, minute: timeResult.minute);
    context.read<ManageFinanceCustomerInvoiceCubit>().onPaymentsDateTimeChanged(widget.index, result);
    _dateTimeController.text = result.toLocalString(AppConstants.localDateTimeFormat);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;
    final primaryCurrency = context.select<ManageFinanceCustomerInvoiceCubit, String>(
      (cubit) => cubit.state.formData.data?.primaryCurrency.code ?? '',
    );

    return Column(
      spacing: Spacing.normal,
      children: [
        TextFormField(
          controller: _descriptionController,
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.text,
          onChanged: (value) {
            context.read<ManageFinanceCustomerInvoiceCubit>().onPaymentsDescriptionChanged(widget.index, value);
          },
          decoration: InputDecoration(
            labelText: localizations.descriptionFieldLabel,
            hintText: localizations.descriptionFieldHint,
            errorText: switch (widget.data.descriptionInput.displayError) {
              InvoiceDescriptionInputError.required => localizations.errorDescriptionRequired,
              null => null,
            },
          ),
        ),
        TextFormField(
          controller: _dateTimeController,
          readOnly: true,
          onTap: _chooseDateAndTime,
          decoration: InputDecoration(
            hintText: localizations.dateTimeFieldHint,
            labelText: localizations.dateAndTimeFieldLabel,
            errorText: switch (widget.data.dateTimeInput.displayError) {
              InvoiceDateTimeInputError.required => localizations.errorDateAndTimeRequired,
              null => null,
            },
            suffixIcon: IconButton(onPressed: _chooseDateAndTime, icon: const SvgIcon(SvgIcons.calendar)),
          ),
        ),
        Row(
          spacing: Spacing.small,
          children: [
            Expanded(
              child: TextFormField(
                controller: _priceController,
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) {
                  context.read<ManageFinanceCustomerInvoiceCubit>().onPaymentsPriceChanged(widget.index, value);
                },
                decoration: InputDecoration(
                  labelText: localizations.amountFieldLabel,
                  prefixText: '$primaryCurrency ',
                  errorText: switch (widget.data.descriptionInput.displayError) {
                    InvoiceDescriptionInputError.required => localizations.errorAmountRequired,
                    null => null,
                  },
                ),
              ),
            ),
            DeleteIconButton(
              onPressed: () {
                context.read<ManageFinanceCustomerInvoiceCubit>().removePayments(widget.index);
              },
            ),
          ],
        ),
      ],
    );
  }
}
