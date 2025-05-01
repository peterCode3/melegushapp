import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/utils/form_inputs/vehicle_characteristics.dart';

import '../logic/manage_vehicle_cubit.dart';
import '../logic/manage_vehicle_state.dart';

class VehicleCharacteristicsView extends StatefulWidget {
  const VehicleCharacteristicsView({super.key});

  @override
  State<VehicleCharacteristicsView> createState() => _VehicleCharacteristicsViewState();
}

class _VehicleCharacteristicsViewState extends State<VehicleCharacteristicsView> {
  late final TextEditingController _manufactureYearController;
  late final TextEditingController _colorController;
  late final TextEditingController _lotIdController;
  late final TextEditingController _buyerIdController;

  @override
  void initState() {
    super.initState();
    final characteristicsForm = context.read<ManageLogisticVehicleCubit>().state.characteristicsForm;
    _manufactureYearController = TextEditingController(text: characteristicsForm.manufactureYearInput.value);
    _colorController = TextEditingController(text: characteristicsForm.colorInput.value);
    _lotIdController = TextEditingController(text: characteristicsForm.lotIdInput.value);
    _buyerIdController = TextEditingController(text: characteristicsForm.buyerIdInput.value);
  }

  @override
  void dispose() {
    _manufactureYearController.dispose();
    _colorController.dispose();
    _lotIdController.dispose();
    _buyerIdController.dispose();
    super.dispose();
  }

  void _onFormDataChanged(BuildContext context, ManageLogisticVehicleState state) {
    if (state.formData.data == null) return;
    _manufactureYearController.text = state.characteristicsForm.manufactureYearInput.value;
    _colorController.text = state.characteristicsForm.colorInput.value;
    _lotIdController.text = state.characteristicsForm.lotIdInput.value;
    _buyerIdController.text = state.characteristicsForm.buyerIdInput.value;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return BlocListener<ManageLogisticVehicleCubit, ManageLogisticVehicleState>(
      listenWhen: (previous, current) => previous.formData.data != current.formData.data,
      listener: _onFormDataChanged,
      child: Card(
        child: Column(
          children: [
            ListTile(title: Text(localizations.vehicleCharacteristicsTitle)),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: Column(
                spacing: Spacing.normal,
                children: [
                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleManufactureYearInput>(
                    selector: (state) => state.characteristicsForm.manufactureYearInput,
                    builder: (context, manufactureYearInput) {
                      return TextFormField(
                        controller: _manufactureYearController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onManufactureYearChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.yearOfManufactureFieldLabel,
                          errorText: switch (manufactureYearInput.displayError) {
                            VehicleManufactureYearInputError.required => localizations.errorManufactureYearRequired,
                            VehicleManufactureYearInputError.invalid => localizations.errorManufactureYearInvalid,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleColorInput>(
                    selector: (state) => state.characteristicsForm.colorInput,
                    builder: (context, colorInput) {
                      return TextFormField(
                        controller: _colorController,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onColorChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.colorFieldLabel,
                          errorText: switch (colorInput.displayError) {
                            VehicleColorInputError.required => localizations.errorColorRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),

                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleLotIdInput>(
                    selector: (state) => state.characteristicsForm.lotIdInput,
                    builder: (context, lotIdInput) {
                      return TextFormField(
                        controller: _lotIdController,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onLotIdChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.lotIdFieldLabel,
                          errorText: switch (lotIdInput.displayError) {
                            VehicleLotIdInputError.required => localizations.errorLotIdRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),

                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleBuyerIdInput>(
                    selector: (state) => state.characteristicsForm.buyerIdInput,
                    builder: (context, buyerIdInput) {
                      return TextFormField(
                        controller: _buyerIdController,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onBuyerIdChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.buyerIdFieldLabel,
                          errorText: switch (buyerIdInput.displayError) {
                            VehicleBuyerIdInputError.required => localizations.errorBuyerIdRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
