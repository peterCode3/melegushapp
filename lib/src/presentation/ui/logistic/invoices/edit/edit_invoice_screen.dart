import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/invoices_bloc.dart';
import '../logic/invoices_event.dart';
import 'logic/edit_invoice_cubit.dart';
import 'logic/edit_invoice_state.dart';
import 'widgets/search_vehicle_sheet.dart';

class EditLogisticInvoiceScreen extends StatelessWidget {
  const EditLogisticInvoiceScreen({super.key, required this.id, this.data});

  final int id;
  final LogisticInvoiceData? data;

  Future<void> _onStatusChanged(BuildContext context, EditLogisticInvoiceState state) async {
    if (state.status case ProgressStatusSuccess<bool>()) {
      showSuccessMessage(context: context, content: 'Invoice updated successfully!');
      context.read<LogisticInvoicesBloc>().add(const LogisticsInvoicesPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return EditLogisticInvoiceCubit(
          id: id,
          invoiceData: data,
          loadingHandler: LoadingDialogHandler(context: context),
          logisticRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<EditLogisticInvoiceCubit, EditLogisticInvoiceState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _EditLogisticInvoiceView(),
      ),
    );
  }
}

class _EditLogisticInvoiceView extends StatelessWidget {
  const _EditLogisticInvoiceView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Scaffold(
      appBar: const AppToolbar(title: Text('Edit Invoice')),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<EditLogisticInvoiceCubit, EditLogisticInvoiceState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<EditLogisticInvoiceCubit>().save() : null,
                  child: const Text('Save'),
                );
              },
            ),
          ],
        ),
      ),
      body: const _EditLogisticInvoiceForm(),
    );
  }
}

class _EditLogisticInvoiceForm extends StatefulWidget {
  const _EditLogisticInvoiceForm();

  @override
  State<_EditLogisticInvoiceForm> createState() => _EditLogisticInvoiceFormState();
}

class _EditLogisticInvoiceFormState extends State<_EditLogisticInvoiceForm> {
  late final TextEditingController _nameController;
  late final TextEditingController _dateTimeController;
  late final TextEditingController _consigneeController;
  late final TextEditingController _destinationController;
  late final TextEditingController _headerController;
  late final TextEditingController _footerController;

  @override
  void initState() {
    super.initState();
    final state = context.read<EditLogisticInvoiceCubit>().state;
    _nameController = TextEditingController(text: state.nameInput.value);
    _dateTimeController = TextEditingController(
      text: state.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat),
    );
    _consigneeController = TextEditingController(text: state.consigneeInput.value);
    _destinationController = TextEditingController(text: state.destinationInput.value);
    _headerController = TextEditingController(text: state.headerInput.value);
    _footerController = TextEditingController(text: state.footerInput.value);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateTimeController.dispose();
    _consigneeController.dispose();
    _destinationController.dispose();
    _headerController.dispose();
    _footerController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateAndTime() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365));
    final lastDate = now.add(const Duration(days: 365));
    final selectedDate = context.read<EditLogisticInvoiceCubit>().state.dateTimeInput.value;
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
    context.read<EditLogisticInvoiceCubit>().onDateTimeChanged(result);
    _dateTimeController.text = result.toLocalString(AppConstants.localDateTimeFormat);
  }

  void _onFormDataUpdated(BuildContext context, EditLogisticInvoiceState state) {
    _nameController.text = state.nameInput.value;
    _dateTimeController.text = state.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat) ?? '';
    _consigneeController.text = state.consigneeInput.value;
    _destinationController.text = state.destinationInput.value;
    _headerController.text = state.headerInput.value;
    _footerController.text = state.footerInput.value;
  }

  Future<void> _addVehicle() async {
    final id = context.read<EditLogisticInvoiceCubit>().id;
    final result = await showCommonBottomSheet<LogisticVehicleData>(
      context: context,
      builder: (context) => SearchVehicleSheet(invoiceId: id),
    );
    if (result != null && mounted) {
      context.read<EditLogisticInvoiceCubit>().onVehicleAdded(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditLogisticInvoiceCubit, EditLogisticInvoiceState>(
      listenWhen: (previous, current) => previous.formData.data != current.formData.data,
      listener: _onFormDataUpdated,
      child: SingleChildScrollView(
        child: SafeArea(
          minimum: const EdgeInsets.all(Spacing.normal),
          child: Column(
            spacing: Spacing.normal,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.medium),
                  child: Column(
                    spacing: Spacing.normal,
                    children: [
                      BlocSelector<EditLogisticInvoiceCubit, EditLogisticInvoiceState, LogisticInvoiceNameInput>(
                        selector: (state) => state.nameInput,
                        builder: (context, nameInput) {
                          return TextFormField(
                            controller: _nameController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => context.read<EditLogisticInvoiceCubit>().onNameChanged(value),
                            decoration: InputDecoration(
                              labelText: 'Name',
                              errorText: switch (nameInput.displayError) {
                                LogisticInvoiceNameInputError.required => 'Name is required!',
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      Builder(
                        builder: (context) {
                          final templates = context.select<EditLogisticInvoiceCubit, List<String>>(
                            (cubit) => cubit.state.formData.data?.templates ?? [],
                          );
                          final typeInput = context.select<EditLogisticInvoiceCubit, LogisticInvoiceTemplateInput>(
                            (cubit) => cubit.state.templateInput,
                          );

                          return DropdownButtonFormField<String>(
                            value: templates.isEmpty ? null : typeInput.value,
                            items: List.generate(templates.length, (index) {
                              final template = templates[index];
                              return DropdownMenuItem(value: template, child: Text(template));
                            }),
                            onChanged: null,
                            decoration: InputDecoration(
                              hintText: 'Select Template',
                              labelText: 'Template',
                              errorText: switch (typeInput.displayError) {
                                LogisticInvoiceTemplateInputError.required => 'Template is required!',
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      BlocSelector<EditLogisticInvoiceCubit, EditLogisticInvoiceState, LogisticInvoiceDateTimeInput>(
                        selector: (state) => state.dateTimeInput,
                        builder: (context, dateTimeInput) {
                          return TextFormField(
                            controller: _dateTimeController,
                            readOnly: true,
                            onTap: _chooseDateAndTime,
                            decoration: InputDecoration(
                              hintText: 'dd/mm/yyyy hh:mm',
                              labelText: 'Date and Time',
                              errorText: switch (dateTimeInput.displayError) {
                                LogisticInvoiceDateTimeInputError.required => 'Date and time is required!',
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
                      BlocSelector<EditLogisticInvoiceCubit, EditLogisticInvoiceState, LogisticInvoiceConsigneeInput>(
                        selector: (state) => state.consigneeInput,
                        builder: (context, consigneeInput) {
                          return TextFormField(
                            controller: _consigneeController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => context.read<EditLogisticInvoiceCubit>().onConsigneeChanged(value),
                            decoration: InputDecoration(
                              labelText: 'Consignee',
                              hintText: 'Enter consignee',
                              errorText: switch (consigneeInput.displayError) {
                                LogisticInvoiceConsigneeInputError.required => 'Consignee is required!',
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      BlocSelector<EditLogisticInvoiceCubit, EditLogisticInvoiceState, LogisticInvoiceDestinationInput>(
                        selector: (state) => state.destinationInput,
                        builder: (context, destinationInput) {
                          return TextFormField(
                            controller: _destinationController,
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.next,
                            onChanged: (value) => context.read<EditLogisticInvoiceCubit>().onDestinationChanged(value),
                            decoration: InputDecoration(
                              labelText: 'Destination',
                              hintText: 'Enter destination',
                              errorText: switch (destinationInput.displayError) {
                                LogisticInvoiceDestinationInputError.required => 'Destination is required!',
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
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.medium),
                  child: Column(
                    spacing: Spacing.normal,
                    children: [
                      BlocSelector<EditLogisticInvoiceCubit, EditLogisticInvoiceState, LogisticInvoiceHeaderInput>(
                        selector: (state) => state.headerInput,
                        builder: (context, headerInput) {
                          return TextFormField(
                            controller: _headerController,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            minLines: 3,
                            maxLines: 5,
                            onChanged: (value) => context.read<EditLogisticInvoiceCubit>().onHeaderChanged(value),
                            decoration: InputDecoration(
                              labelText: 'Invoice Header',
                              hintText: 'Enter header content ...',
                              errorText: switch (headerInput.displayError) {
                                LogisticInvoiceHeaderInputError.required => 'Invoice header is required!',
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      BlocSelector<EditLogisticInvoiceCubit, EditLogisticInvoiceState, LogisticInvoiceFooterInput>(
                        selector: (state) => state.footerInput,
                        builder: (context, footerInput) {
                          return TextFormField(
                            controller: _footerController,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            minLines: 3,
                            maxLines: 5,
                            onChanged: (value) => context.read<EditLogisticInvoiceCubit>().onFooterChanged(value),
                            decoration: InputDecoration(
                              labelText: 'Invoice Footer',
                              hintText: 'Enter footer content ...',
                              errorText: switch (footerInput.displayError) {
                                LogisticInvoiceFooterInputError.required => 'Invoice footer is required!',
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
                    const ListTile(
                      contentPadding: EdgeInsets.symmetric(horizontal: Spacing.medium),
                      title: Text('Vehicle List'),
                    ),
                    const Divider(),
                    BlocSelector<EditLogisticInvoiceCubit, EditLogisticInvoiceState, List<LogisticVehicleData>>(
                      selector: (state) => state.vehicles,
                      builder: (context, vehicles) {
                        final languageCode = context.locale.languageCode;
                        final ThemeData(:colorScheme) = context.theme;

                        if (vehicles.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(Spacing.medium),
                            child: Text('No Vehicles Selected!', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                          );
                        }
                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: vehicles.length,
                          padding: const EdgeInsets.all(Spacing.medium),
                          separatorBuilder: (context, index) => const Gap(Spacing.small),
                          itemBuilder: (context, index) {
                            final vehicle = vehicles[index];

                            return Card(
                              clipBehavior: Clip.antiAlias,
                              color: colorScheme.surfaceContainerHigh,
                              shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.outline)),
                              child: ListTile(
                                contentPadding: const EdgeInsetsDirectional.only(start: Spacing.medium),
                                title: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: vehicle.manufacturer),
                                      if (vehicle.characteristics?.color != null) ...[
                                        const TextSpan(text: ' - '),
                                        TextSpan(
                                          text: '${vehicle.characteristics?.color}, ${vehicle.characteristics?.year}',
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('VIN : ${vehicle.vin}'),
                                    if (vehicle.customer != null) Text('Customer : ${vehicle.customer!.fullName}'),
                                    if (vehicle.destination != null)
                                      Text(
                                        'Destinations : ${vehicle.destination!.country.byLocale(languageCode)}, '
                                        '${vehicle.destination!.city.byLocale(languageCode)}',
                                      ),
                                  ],
                                ),
                                trailing: IconButton(
                                  onPressed: () {
                                    context.read<EditLogisticInvoiceCubit>().onVehicleRemoved(index);
                                  },
                                  color: colorScheme.error,
                                  icon: const SvgIcon(SvgIcons.delete),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),

                    const Divider(),
                    TextButton.icon(
                      onPressed: _addVehicle,
                      icon: const SvgIcon(SvgIcons.add),
                      label: const Text('Add Vehicle'),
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
