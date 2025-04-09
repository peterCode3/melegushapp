import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/manage_vehicle_cubit.dart';

class VehicleDeliveryHistoryView extends StatelessWidget {
  const VehicleDeliveryHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;

    return Card(
      child: Column(
        children: [
          const ListTile(title: Text('Delivery History')),
          const Divider(),
          Builder(
            builder: (context) {
              final histories = context.select<ManageLogisticVehicleCubit, List<DeliveryHistoryForm>>(
                (cubit) => cubit.state.deliveryHistory,
              );

              if (histories.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(Spacing.normal),
                  child: Text('No history added!', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                );
              } else {
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: histories.length,
                  padding: EdgeInsets.zero,
                  separatorBuilder: (context, index) {
                    return Divider(
                      indent: Spacing.normal,
                      endIndent: Spacing.normal,
                      color: colorScheme.outlineVariant,
                    );
                  },
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(Spacing.normal),
                      child: _VehicleDeliveryHistoryForm(historyForm: histories[index], index: index),
                    );
                  },
                );
              }
            },
          ),

          const Divider(),
          TextButton.icon(
            onPressed: () {
              context.read<ManageLogisticVehicleCubit>().addDeliveryHistory();
            },
            icon: const SvgIcon(SvgIcons.add),
            label: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _VehicleDeliveryHistoryForm extends StatefulWidget {
  const _VehicleDeliveryHistoryForm({required this.historyForm, required this.index});

  final int index;
  final DeliveryHistoryForm historyForm;

  @override
  State<_VehicleDeliveryHistoryForm> createState() => _VehicleDeliveryHistoryFormState();
}

class _VehicleDeliveryHistoryFormState extends State<_VehicleDeliveryHistoryForm> {
  late final TextEditingController _dateAndTimeController;

  @override
  void initState() {
    super.initState();
    _dateAndTimeController = TextEditingController(
      text: widget.historyForm.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat),
    );
  }

  @override
  void dispose() {
    _dateAndTimeController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateTime() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365));
    final lastDate = now.add(const Duration(days: 365));
    final initialDateTime = widget.historyForm.dateTimeInput.value;

    final dateResult = await showDatePicker(
      context: context,
      initialDate: initialDateTime,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (dateResult == null || !mounted) return;

    final timeResult = await showTimePicker(
      context: context,
      initialTime: initialDateTime == null ? TimeOfDay.now() : TimeOfDay.fromDateTime(initialDateTime),
    );
    if (timeResult == null || !mounted) return;

    final result = dateResult.copyWith(hour: timeResult.hour, minute: timeResult.minute);
    context.read<ManageLogisticVehicleCubit>().onDeliveryDateChanged(widget.index, result);
    _dateAndTimeController.text = result.toLocalString(AppConstants.localDateTimeFormat);
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;

    return Column(
      spacing: Spacing.normal,
      children: [
        Row(
          spacing: Spacing.small,
          children: [
            Expanded(
              child: Builder(
                builder: (context) {
                  final statuses = context.select<ManageLogisticVehicleCubit, List<StatusData>>(
                    (cubit) => cubit.state.formData.data?.status ?? [],
                  );

                  return DropdownButtonFormField(
                    value: statuses.isEmpty ? null : widget.historyForm.statusInput.value,
                    items: List.generate(statuses.length, (index) {
                      final status = statuses[index];
                      return DropdownMenuItem(
                        value: status.id,
                        child: Text(status.name.byLocale(languageCode), softWrap: false, overflow: TextOverflow.fade),
                      );
                    }),
                    isExpanded: true,
                    onChanged: (value) {
                      context.read<ManageLogisticVehicleCubit>().onDeliveryStatusChanged(widget.index, value);
                    },
                    decoration: InputDecoration(
                      labelText: 'Status',
                      errorText: switch (widget.historyForm.statusInput.displayError) {
                        DeliveryStatusInputError.required => 'Status is required!',
                        null => null,
                      },
                    ),
                  );
                },
              ),
            ),
            DeleteIconButton(
              onPressed: () => context.read<ManageLogisticVehicleCubit>().removeDeliveryHistory(widget.index),
            ),
          ],
        ),
        TextFormField(
          controller: _dateAndTimeController,
          readOnly: true,
          onTap: _chooseDateTime,
          decoration: InputDecoration(
            hintText: 'dd/mm/yyyy hh:mm',
            labelText: 'Date and Time',
            errorText: switch (widget.historyForm.dateTimeInput.displayError) {
              DeliveryDateTimeInputError.required => 'Date and time is required!',
              null => null,
            },
            suffixIcon: IconButton(onPressed: _chooseDateTime, icon: const SvgIcon(SvgIcons.calendar)),
          ),
        ),
      ],
    );
  }
}
