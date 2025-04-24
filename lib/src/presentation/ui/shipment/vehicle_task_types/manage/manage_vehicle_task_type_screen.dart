import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/logic/localization.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/vehicle_task_type_bloc.dart';
import '../logic/vehicle_task_type_event.dart';
import 'logic/manage_vehicle_task_type_cubit.dart';
import 'logic/manage_vehicle_task_type_state.dart';
import 'widgets/shipment_type_sheet.dart';

class ManageShipmentVehicleTaskTypeScreen extends StatelessWidget {
  const ManageShipmentVehicleTaskTypeScreen({super.key, this.id, this.data});

  final int? id;
  final VehicleTaskTypeData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageShipmentVehicleTaskTypeState state) async {
    if (state.status case ProgressStatusSuccess<VehicleTaskTypeData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.vehicleTaskTypeUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.vehicleTaskTypeCreatedSuccessMessage);
      }
      context.read<VehicleTaskTypeBloc>().add(const VehicleTaskTypePageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageShipmentVehicleTaskTypeCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          shipmentRepository: RepositoryProvider.of(context),
        )..fetchFormData();
      },
      child: BlocListener<ManageShipmentVehicleTaskTypeCubit, ManageShipmentVehicleTaskTypeState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageShipmentVehicleTaskTypeView(),
      ),
    );
  }
}

class _ManageShipmentVehicleTaskTypeView extends StatelessWidget {
  const _ManageShipmentVehicleTaskTypeView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    final bool isEdit = context.select<ManageShipmentVehicleTaskTypeCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(
          isEdit ? localizations.editVehicleTaskTypeScreenTitle : localizations.newVehicleTaskTypeScreenTitle,
        ),
      ),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageShipmentVehicleTaskTypeCubit, ManageShipmentVehicleTaskTypeState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageShipmentVehicleTaskTypeCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageShipmentVehicleTaskTypeForm(),
    );
  }
}

class _ManageShipmentVehicleTaskTypeForm extends StatefulWidget {
  const _ManageShipmentVehicleTaskTypeForm();

  @override
  State<_ManageShipmentVehicleTaskTypeForm> createState() => _ManageShipmentVehicleTaskTypeFormState();
}

class _ManageShipmentVehicleTaskTypeFormState extends State<_ManageShipmentVehicleTaskTypeForm> {
  late final TextEditingController _englishNameController;
  late final TextEditingController _russianNameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageShipmentVehicleTaskTypeCubit>().state;
    _englishNameController = TextEditingController(text: state.englishNameInput.value);
    _russianNameController = TextEditingController(text: state.russianNameInput.value);
  }

  @override
  void dispose() {
    _englishNameController.dispose();
    _russianNameController.dispose();
    super.dispose();
  }

  Future<void> _selectAssignedTo() async {
    final state = context.read<ManageShipmentVehicleTaskTypeCubit>().state;

    final result = await showCommonBottomSheet<List<CustomerData>>(
      context: context,
      builder: (context) {
        return CustomerSelectionSheet(
          customers: state.formData.data?.employees ?? [],
          selectedCustomers: state.assignedToInput.value,
        );
      },
    );
    if (result != null && mounted) {
      context.read<ManageShipmentVehicleTaskTypeCubit>().onAssignedToChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: CompatConstrainedBox(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.normal),
              child: Column(
                spacing: Spacing.normal,
                children: [
                  BlocSelector<
                    ManageShipmentVehicleTaskTypeCubit,
                    ManageShipmentVehicleTaskTypeState,
                    ShipmentVehicleTaskTypeNameInput
                  >(
                    selector: (state) => state.englishNameInput,
                    builder: (context, englishNameInput) {
                      return TextFormField(
                        controller: _englishNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged:
                            (value) => context.read<ManageShipmentVehicleTaskTypeCubit>().onEnglishNameChanged(value),
                        decoration: InputDecoration(
                          labelText: '${localizations.nameFieldLabel} (${Language.english.name})',
                          errorText: switch (englishNameInput.displayError) {
                            ShipmentVehicleTaskTypeNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<
                    ManageShipmentVehicleTaskTypeCubit,
                    ManageShipmentVehicleTaskTypeState,
                    ShipmentVehicleTaskTypeNameInput
                  >(
                    selector: (state) => state.russianNameInput,
                    builder: (context, russianNameInput) {
                      return TextFormField(
                        controller: _russianNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged:
                            (value) => context.read<ManageShipmentVehicleTaskTypeCubit>().onRussianNameChanged(value),
                        decoration: InputDecoration(
                          labelText: '${localizations.nameFieldLabel} (${Language.russian.name})',
                          errorText: switch (russianNameInput.displayError) {
                            ShipmentVehicleTaskTypeNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),

                  BlocSelector<
                    ManageShipmentVehicleTaskTypeCubit,
                    ManageShipmentVehicleTaskTypeState,
                    ShipmentVehicleTaskAssignedToInput
                  >(
                    selector: (state) => state.assignedToInput,
                    builder: (context, assignedToInput) {
                      return GestureDetector(
                        onTap: _selectAssignedTo,
                        child: InputDecorator(
                          isEmpty: assignedToInput.value.isEmpty,
                          decoration: InputDecoration(
                            labelText: localizations.assignedToFieldLabel,
                            hintText: localizations.assignedToFieldHint,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            errorText: switch (assignedToInput.displayError) {
                              ShipmentVehicleTaskAssignedToInputError.required => localizations.errorAssignedToRequired,
                              null => null,
                            },
                          ),
                          child: Wrap(
                            spacing: Spacing.small,
                            runSpacing: Spacing.small,
                            children: List.generate(assignedToInput.value.length, (index) {
                              final customer = assignedToInput.value.elementAt(index);
                              return Chip(
                                clipBehavior: Clip.antiAlias,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                label: Text(customer.fullName),
                                deleteIcon: const SvgIcon(SvgIcons.close),
                                onDeleted: () {
                                  context.read<ManageShipmentVehicleTaskTypeCubit>().onAssignedToRemoved(customer.id);
                                },
                              );
                            }),
                          ),
                        ),
                      );
                    },
                  ),

                  Builder(
                    builder: (context) {
                      return FileInputField(
                        label: localizations.iconFieldLabel,
                        attachment: context.select<ManageShipmentVehicleTaskTypeCubit, FileAttachment?>(
                          (cubit) => cubit.state.icon.value,
                        ),
                        file: context.select<ManageShipmentVehicleTaskTypeCubit, XFile?>(
                          (cubit) => cubit.state.iconFile.value,
                        ),
                        onSelectFile: () => context.read<ManageShipmentVehicleTaskTypeCubit>().onSelectIcon(),
                        onRemoveFile: () => context.read<ManageShipmentVehicleTaskTypeCubit>().onRemoveIcon(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
