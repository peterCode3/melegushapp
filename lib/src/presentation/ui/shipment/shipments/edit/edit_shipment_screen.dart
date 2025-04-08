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

import '../logic/shipment_bloc.dart';
import '../logic/shipment_event.dart';
import 'logic/edit_shipment_cubit.dart';
import 'logic/edit_shipment_state.dart';
import 'widgets/search_vehicle_sheet.dart';

class EditShipmentScreen extends StatelessWidget {
  const EditShipmentScreen({super.key, required this.id, this.data});

  final int id;
  final ShipmentData? data;

  Future<void> _onStatusChanged(BuildContext context, EditShipmentState state) async {
    if (state.status case ProgressStatusSuccess<bool>()) {
      showSuccessMessage(context: context, content: 'Shipment updated successfully!');
      context.read<ShipmentsBloc>().add(const ShipmentPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return EditShipmentCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          shipmentRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<EditShipmentCubit, EditShipmentState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _EditShipmentView(),
      ),
    );
  }
}

class _EditShipmentView extends StatelessWidget {
  const _EditShipmentView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Scaffold(
      appBar: const AppToolbar(title: Text('Edit Shipment')),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<EditShipmentCubit, EditShipmentState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<EditShipmentCubit>().save() : null,
                  child: const Text('Save'),
                );
              },
            ),
          ],
        ),
      ),
      body: const _EditShipmentForm(),
    );
  }
}

class _EditShipmentForm extends StatefulWidget {
  const _EditShipmentForm();

  @override
  State<_EditShipmentForm> createState() => _EditShipmentFormState();
}

class _EditShipmentFormState extends State<_EditShipmentForm> {
  late final TextEditingController _dateTimeController;
  late final TextEditingController _completionDateTimeController;

  @override
  void initState() {
    super.initState();
    final state = context.read<EditShipmentCubit>().state;
    _dateTimeController = TextEditingController(
      text: state.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat),
    );
    _completionDateTimeController = TextEditingController(
      text: state.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat),
    );
  }

  @override
  void dispose() {
    _dateTimeController.dispose();
    _completionDateTimeController.dispose();
    super.dispose();
  }

  Future<DateTime?> _chooseDateAndTime(DateTime? initialDateTime) async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365));
    final lastDate = now.add(const Duration(days: 365));
    final dateResult = await showDatePicker(
      context: context,
      initialDate: initialDateTime,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (dateResult == null || !mounted) return null;

    final timeResult = await showTimePicker(
      context: context,
      initialTime: initialDateTime == null ? TimeOfDay.now() : TimeOfDay.fromDateTime(initialDateTime),
    );
    if (timeResult == null || !mounted) return null;
    return dateResult.copyWith(hour: timeResult.hour, minute: timeResult.minute);
  }

  void _onFormDataUpdated(BuildContext context, EditShipmentState state) {
    _dateTimeController.text = state.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat) ?? '';
    _completionDateTimeController.text =
        state.completeDateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat) ?? '';
  }

  /*Future<void> _addVehicle() async {
    final result = await showCommonBottomSheet<LogisticVehicleData>(
      context: context,
      builder: (context) => const SearchVehicleSheet(),
    );
    if (result != null && mounted) {
      context.read<EditShipmentCubit>().onVehicleAdded(result);
    }
  }*/

  Future<void> _chooseShipmentDateAndTime() async {
    final selectedDate = context.read<EditShipmentCubit>().state.dateTimeInput.value;
    final result = await _chooseDateAndTime(selectedDate);
    if (result != null && mounted) {
      context.read<EditShipmentCubit>().onDateTimeChanged(result);
      _dateTimeController.text = result.toLocalString(AppConstants.localDateTimeFormat);
    }
  }

  Future<void> _chooseCompleteDateAndTime() async {
    final selectedDate = context.read<EditShipmentCubit>().state.completeDateTimeInput.value;
    final result = await _chooseDateAndTime(selectedDate);
    if (result != null && mounted) {
      context.read<EditShipmentCubit>().onCompleteDateTimeChanged(result);
      _completionDateTimeController.text = result.toLocalString(AppConstants.localDateTimeFormat);
    }
  }

  Future<void> _addVehicle() async {
    final cubit = context.read<EditShipmentCubit>();
    final result = await showCommonBottomSheet<LogisticVehicleData>(
      context: context,
      builder: (context) {
        return ShipmentSearchVehicleSheet(shipmentId: cubit.id, shipmentTypeId: cubit.state.typeInput.value!);
      },
    );
    if (result != null && mounted) {
      cubit.onVehicleAdded(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    return BlocListener<EditShipmentCubit, EditShipmentState>(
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
                      Builder(
                        builder: (context) {
                          final shipmentTypes = context.select<EditShipmentCubit, List<ShipmentTypeData>>(
                            (cubit) => cubit.state.formData.data?.shipmentType ?? [],
                          );
                          final typeInput = context.select<EditShipmentCubit, ShipmentTypeInput>(
                            (cubit) => cubit.state.typeInput,
                          );

                          return DropdownButtonFormField<int>(
                            value: shipmentTypes.isEmpty ? null : typeInput.value,
                            items: List.generate(shipmentTypes.length, (index) {
                              final type = shipmentTypes[index];
                              return DropdownMenuItem(
                                value: type.id,
                                child: Text(
                                  type.name.byLocale(languageCode),
                                  softWrap: false,
                                  overflow: TextOverflow.fade,
                                ),
                              );
                            }),
                            onChanged: null,
                            isExpanded: true,
                            decoration: InputDecoration(
                              hintText: 'Shipment Type',
                              labelText: 'Shipment Type',
                              errorText: switch (typeInput.displayError) {
                                ShipmentTypeInputError.required => 'Shipment company is required!',
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      Builder(
                        builder: (context) {
                          final companies = context.select<EditShipmentCubit, List<ShipmentCompanyData>>(
                            (cubit) => cubit.state.formData.data?.company ?? [],
                          );
                          final companyInput = context.select<EditShipmentCubit, ShipmentCompanyInput>(
                            (cubit) => cubit.state.companyInput,
                          );

                          return DropdownButtonFormField<int>(
                            value: companies.isEmpty ? null : companyInput.value,
                            items: List.generate(companies.length, (index) {
                              final company = companies[index];
                              return DropdownMenuItem(
                                value: company.id,
                                child: Text(company.name, softWrap: false, overflow: TextOverflow.fade),
                              );
                            }),
                            onChanged: (value) {
                              if (value != null) {
                                context.read<EditShipmentCubit>().onCompanyChanged(value);
                              }
                            },
                            isExpanded: true,
                            decoration: InputDecoration(
                              hintText: 'Transport Company',
                              labelText: 'Transport Company',
                              errorText: switch (companyInput.displayError) {
                                ShipmentCompanyInputError.required => 'Transport company is required!',
                                null => null,
                              },
                            ),
                          );
                        },
                      ),
                      BlocSelector<EditShipmentCubit, EditShipmentState, ShipmentDateTimeInput>(
                        selector: (state) => state.dateTimeInput,
                        builder: (context, dateTimeInput) {
                          return TextFormField(
                            controller: _dateTimeController,
                            readOnly: true,
                            onTap: _chooseShipmentDateAndTime,
                            decoration: InputDecoration(
                              hintText: 'dd/mm/yyyy hh:mm',
                              labelText: 'Date and Time',
                              errorText: switch (dateTimeInput.displayError) {
                                ShipmentDateTimeInputError.required => 'Date and time is required!',
                                null => null,
                              },
                              suffixIcon: IconButton(
                                onPressed: _chooseShipmentDateAndTime,
                                icon: const SvgIcon(SvgIcons.calendar),
                              ),
                            ),
                          );
                        },
                      ),
                      BlocSelector<EditShipmentCubit, EditShipmentState, ShipmentDateTimeInput>(
                        selector: (state) => state.dateTimeInput,
                        builder: (context, dateTimeInput) {
                          return TextFormField(
                            controller: _completionDateTimeController,
                            readOnly: true,
                            onTap: _chooseCompleteDateAndTime,
                            decoration: InputDecoration(
                              hintText: 'dd/mm/yyyy hh:mm',
                              labelText: 'Completion Date and Time',
                              errorText: switch (dateTimeInput.displayError) {
                                ShipmentDateTimeInputError.required => 'Completion Date and time is required!',
                                null => null,
                              },
                              suffixIcon: IconButton(
                                onPressed: _chooseCompleteDateAndTime,
                                icon: const SvgIcon(SvgIcons.calendar),
                              ),
                            ),
                          );
                        },
                      ),
                      BlocSelector<EditShipmentCubit, EditShipmentState, bool>(
                        selector: (state) => state.completed,
                        builder: (context, completed) {
                          return SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            inactiveThumbColor: colorScheme.onSurfaceVariant,
                            visualDensity: VisualDensity.compact,
                            controlAffinity: ListTileControlAffinity.trailing,
                            value: completed,
                            onChanged: (value) => context.read<EditShipmentCubit>().onCompleteChanged(value),
                            title: const Text('Completed'),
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
                    BlocSelector<EditShipmentCubit, EditShipmentState, List<LogisticVehicleData>>(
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
                                    context.read<EditShipmentCubit>().onVehicleRemoved(index);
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
