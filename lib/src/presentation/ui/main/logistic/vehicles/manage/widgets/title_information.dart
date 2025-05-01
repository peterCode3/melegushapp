import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/constants.dart';
import 'package:melegush/src/utils/extensions/date_time_extensions.dart';
import 'package:melegush/src/utils/form_inputs/vehicle_title.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/manage_vehicle_cubit.dart';
import '../logic/manage_vehicle_state.dart';

class VehicleTitleInformationView extends StatefulWidget {
  const VehicleTitleInformationView({super.key});

  @override
  State<VehicleTitleInformationView> createState() => _VehicleTitleInformationViewState();
}

class _VehicleTitleInformationViewState extends State<VehicleTitleInformationView> {
  late final TextEditingController _dateController;
  late final TextEditingController _titleNumberController;
  late final TextEditingController _stateController;
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    final titleForm = context.read<ManageLogisticVehicleCubit>().state.titleForm;
    _dateController = TextEditingController(
      text: titleForm.dateInput.value?.toLocalString(AppConstants.localDateFormat),
    );
    _titleNumberController = TextEditingController(text: titleForm.numberInput.value);
    _stateController = TextEditingController(text: titleForm.stateInput.value);
    _amountController = TextEditingController(text: titleForm.amountInput.value);
  }

  @override
  void dispose() {
    _dateController.dispose();
    _titleNumberController.dispose();
    _stateController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365));
    final lastDate = now.add(const Duration(days: 365));
    final initialDateTime = context.read<ManageLogisticVehicleCubit>().state.titleForm.dateInput.value;

    final result = await showDatePicker(
      context: context,
      initialDate: initialDateTime,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (result == null || !mounted) return;

    context.read<ManageLogisticVehicleCubit>().onTitleDateChanged(result);
    _dateController.text = result.toLocalString(AppConstants.localDateFormat);
  }

  void _onFormDataChanged(BuildContext context, ManageLogisticVehicleState state) {
    if (state.formData.data != null) {
      final titleForm = state.titleForm;

      _dateController.text = titleForm.dateInput.value?.toLocalString(AppConstants.localDateFormat) ?? '';
      _titleNumberController.text = titleForm.numberInput.value;
      _stateController.text = titleForm.stateInput.value;
      _amountController.text = titleForm.amountInput.value;
    }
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
            ListTile(title: Text(localizations.vehicleTitleInformationTitle)),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
              child: Column(
                spacing: Spacing.normal,
                children: [
                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleTitleInput>(
                    selector: (state) => state.titleForm.titleInput,
                    builder: (context, state) {
                      return DropdownButtonFormField(
                        value: state.value,
                        items: [
                          DropdownMenuItem(value: true, child: Text(localizations.yesLabel)),
                          DropdownMenuItem(value: false, child: Text(localizations.noLabel)),
                        ],
                        onChanged: (value) {
                          if (value != null) context.read<ManageLogisticVehicleCubit>().onTitleChanged(value);
                        },
                        decoration: InputDecoration(labelText: localizations.titleFieldLabel),
                      );
                    },
                  ),

                  Builder(
                    builder: (context) {
                      final types = context.select<ManageLogisticVehicleCubit, List<List<String>>>(
                        (cubit) => cubit.state.formData.data?.titleType ?? [],
                      );
                      final typeInput = context.select<ManageLogisticVehicleCubit, VehicleTitleTypeInput>(
                        (cubit) => cubit.state.titleForm.typeInput,
                      );
                      return DropdownButtonFormField(
                        value: types.isEmpty ? null : typeInput.value,
                        items: types.map((e) => DropdownMenuItem(value: e.first, child: Text(e.last))).toList(),
                        onChanged: (value) {
                          if (value != null) context.read<ManageLogisticVehicleCubit>().onTitleTypeChanged(value);
                        },
                        decoration: InputDecoration(
                            labelText: localizations.titleTypeFieldLabel, hintText: localizations.titleTypeFieldHint),
                      );
                    },
                  ),
                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleTitleDateInput>(
                    selector: (state) => state.titleForm.dateInput,
                    builder: (context, dateInput) {
                      return TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        onTap: _chooseDate,
                        decoration: InputDecoration(
                          hintText: localizations.dateFieldHint,
                          labelText: localizations.titleReceivedDateFieldLabel,
                          suffixIcon: IconButton(onPressed: _chooseDate, icon: const SvgIcon(SvgIcons.calendar)),
                        ),
                      );
                    },
                  ),

                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleTitleNumberInput>(
                    selector: (state) => state.titleForm.numberInput,
                    builder: (context, numberInput) {
                      return TextFormField(
                        controller: _titleNumberController,
                        onChanged: (value) => context.read<ManageLogisticVehicleCubit>().onTitleNumberChanged(value),
                        decoration: InputDecoration(labelText: localizations.titleNumberFieldLabel),
                      );
                    },
                  ),

                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleTitleStateInput>(
                    selector: (state) => state.titleForm.stateInput,
                    builder: (context, stateInput) {
                      return TextFormField(
                        controller: _stateController,
                        onChanged: (value) => context.read<ManageLogisticVehicleCubit>().onTitleStateChanged(value),
                        decoration: InputDecoration(labelText: localizations.titleStateFieldLabel),
                      );
                    },
                  ),

                  BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, VehicleTitleAmountInput>(
                    selector: (state) => state.titleForm.amountInput,
                    builder: (context, amountInput) {
                      return TextFormField(
                        controller: _amountController,
                        textInputAction: TextInputAction.done,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (value) => context.read<ManageLogisticVehicleCubit>().onTitleAmountChanged(value),
                        decoration: InputDecoration(labelText: localizations.titleAmountFieldLabel),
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
