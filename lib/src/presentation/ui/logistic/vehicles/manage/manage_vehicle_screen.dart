import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/helpers/permission_handler.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/vehicles_bloc.dart';
import '../logic/vehicles_event.dart';
import 'logic/manage_vehicle_cubit.dart';
import 'logic/manage_vehicle_state.dart';
import 'widgets/characteristics.dart';
import 'widgets/delivery_history.dart';
import 'widgets/document.dart';
import 'widgets/photos.dart';
import 'widgets/title_information.dart';

class ManageLogisticVehicleScreen extends StatelessWidget {
  const ManageLogisticVehicleScreen({super.key, this.id, this.data});

  final int? id;
  final LogisticVehicleData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageLogisticVehicleState state) async {
    if (state.status case ProgressStatusSuccess<PartialLogisticVehicleData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.vehicleUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.vehicleAddedSuccessMessage);
      }
      context.read<LogisticVehiclesBloc>().add(const LogisticVehiclesPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageLogisticVehicleCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          photosPermissionHandler: PhotosPermissionHandler(context),
          logisticRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<ManageLogisticVehicleCubit, ManageLogisticVehicleState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageLogisticVehicleView(),
      ),
    );
  }
}

class _ManageLogisticVehicleView extends StatelessWidget {
  const _ManageLogisticVehicleView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    bool isEdit = context.select<ManageLogisticVehicleCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(isEdit ? localizations.editVehicleScreenTitle : localizations.newVehicleScreenTitle),
      ),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageLogisticVehicleCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const SingleChildScrollView(
        child: SafeArea(
          minimum: EdgeInsets.all(Spacing.medium),
          child: CompatConstrainedBox(
            child: Column(
              spacing: Spacing.medium,
              children: [
                _VehicleMainDataForm(),
                VehicleCharacteristicsView(),
                VehicleTitleInformationView(),
                VehicleDeliveryHistoryView(),
                VehicleDocumentsView(),
                VehiclePhotosView(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VehicleMainDataForm extends StatefulWidget {
  const _VehicleMainDataForm();

  @override
  State<_VehicleMainDataForm> createState() => _VehicleMainDataFormState();
}

class _VehicleMainDataFormState extends State<_VehicleMainDataForm> {
  late final TextEditingController _manufacturerController;
  late final TextEditingController _modelController;
  late final TextEditingController _vinController;
  late final TextEditingController _containerNumberController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageLogisticVehicleCubit>().state;
    _manufacturerController = TextEditingController(text: state.manufacturerInput.value);
    _modelController = TextEditingController(text: state.modelInput.value);
    _vinController = TextEditingController(text: state.vinInput.value);
    _containerNumberController = TextEditingController(text: state.containerNumberInput.value);
  }

  @override
  void dispose() {
    _manufacturerController.dispose();
    _modelController.dispose();
    _vinController.dispose();
    _containerNumberController.dispose();
    super.dispose();
  }

  void _onFormDataChanged(BuildContext context, ManageLogisticVehicleState state) {
    if (state.formData.data == null) return;
    _manufacturerController.text = state.manufacturerInput.value;
    _modelController.text = state.modelInput.value;
    _vinController.text = state.vinInput.value;
    _containerNumberController.text = state.containerNumberInput.value;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return BlocListener<ManageLogisticVehicleCubit, ManageLogisticVehicleState>(
      listenWhen: (previous, current) => previous.formData.data != current.formData.data,
      listener: _onFormDataChanged,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.normal),
          child: Column(
            children: [
              Column(
                spacing: Spacing.normal,
                children: [
                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleManufacturerInput>(
                    selector: (state) => state.manufacturerInput,
                    builder: (context, state) {
                      return TextFormField(
                        controller: _manufacturerController,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onManufacturerChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.manufacturerFieldLabel,
                          errorText: switch (state.displayError) {
                            VehicleManufacturerInputError.required => localizations.errorManufacturerRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),

                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleModelInput>(
                    selector: (state) => state.modelInput,
                    builder: (context, modelInput) {
                      return TextFormField(
                        controller: _modelController,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onModelChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.modelFieldLabel,
                          errorText: switch (modelInput.displayError) {
                            VehicleModelInputError.required => localizations.errorModelRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),

                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleVinInput>(
                    selector: (state) => state.vinInput,
                    builder: (context, vinInput) {
                      return TextFormField(
                        controller: _vinController,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onVinChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.VinNumberFieldLabel,
                          errorText: switch (vinInput.displayError) {
                            VehicleVinInputError.required => localizations.errorVinNumberRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),

                  Builder(
                    builder: (context) {
                      final customers = context.select<ManageLogisticVehicleCubit, List<CustomerData>>(
                        (cubit) => cubit.state.formData.data?.customer ?? [],
                      );
                      final customerInput = context.select<ManageLogisticVehicleCubit, VehicleCustomerInput>(
                        (cubit) => cubit.state.customerInput,
                      );

                      return DropdownButtonFormField(
                        value: customers.isEmpty ? null : customerInput.value,
                        items: List.generate(customers.length, (index) {
                          final customer = customers[index];
                          return DropdownMenuItem(value: customer.id, child: Text(customer.fullName));
                        }),
                        isExpanded: true,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onCustomerChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.customerFieldLabel,
                          errorText: switch (customerInput.displayError) {
                            VehicleCustomerInputError.required => localizations.errorCustomerRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),

                  Builder(
                    builder: (context) {
                      final destinations = context.select<ManageLogisticVehicleCubit, List<LogisticDestinationData>>(
                        (cubit) => cubit.state.formData.data?.destination ?? [],
                      );
                      final destinationInput = context.select<ManageLogisticVehicleCubit, VehicleDestinationInput>(
                        (cubit) => cubit.state.destinationInput,
                      );
                      final languageCode = context.locale.languageCode;

                      return DropdownButtonFormField(
                        value: destinations.isEmpty ? null : destinationInput.value,
                        items: List.generate(destinations.length, (index) {
                          final destination = destinations[index];
                          return DropdownMenuItem(
                            value: destination.id,
                            child: Text(
                              [
                                destination.country.byLocale(languageCode),
                                destination.city.byLocale(languageCode),
                              ].join(', '),
                            ),
                          );
                        }),
                        isExpanded: true,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onDestinationChanged(value);
                        },
                        decoration: InputDecoration(labelText: localizations.deliveryDestinationFieldLabel),
                      );
                    },
                  ),
                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleContainerNumberInput>(
                    selector: (state) => state.containerNumberInput,
                    builder: (context, containerNumberInput) {
                      return TextFormField(
                        controller: _containerNumberController,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onContainerNumberChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.containerNumberFieldLabel,
                          errorText: switch (containerNumberInput.displayError) {
                            VehicleContainerNumberInputError.required => localizations.errorContainerNumberRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
              const Gap(Spacing.small),
              BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, bool>(
                selector: (state) => state.keys,
                builder: (context, keys) {
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    inactiveThumbColor: colorScheme.onSurfaceVariant,
                    visualDensity: VisualDensity.compact,
                    controlAffinity: ListTileControlAffinity.trailing,
                    value: keys,
                    onChanged: (value) => context.read<ManageLogisticVehicleCubit>().onKeysChanged(value),
                    title: Text(localizations.keysLabel),
                  );
                },
              ),
              BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, bool>(
                selector: (state) => state.hybrid,
                builder: (context, hybrid) {
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    inactiveThumbColor: colorScheme.onSurfaceVariant,
                    visualDensity: VisualDensity.compact,
                    controlAffinity: ListTileControlAffinity.trailing,
                    value: hybrid,
                    onChanged: (value) => context.read<ManageLogisticVehicleCubit>().onHybridChanged(value),
                    title: Text(localizations.hybridLabel),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
