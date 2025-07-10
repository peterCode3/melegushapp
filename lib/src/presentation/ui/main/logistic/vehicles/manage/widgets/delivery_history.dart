import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/delivery_status_type_helper.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/manage_vehicle_cubit.dart';

class VehicleDeliveryHistoryView extends StatelessWidget {
  const VehicleDeliveryHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;
    final localizations = context.localizations;

    return Card(
      child: Column(
        children: [
          ListTile(title: Text(localizations.deliveryHistoryTitle)),
          const Divider(),
          Builder(
            builder: (context) {
              final histories = context.select<ManageLogisticVehicleCubit, List<DeliveryHistoryForm>>(
                (cubit) => cubit.state.deliveryHistory,
              );

              if (histories.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(Spacing.normal),
                  child: Text(
                    localizations.emptyHistoryMessage,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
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
            label: Text(localizations.addButtonLabel),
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
  late final TextEditingController _exportDateController;
  late final TextEditingController _etaDateController;
  late final TextEditingController _bookingNumberController;
  late final TextEditingController _loadingDateController;

  @override
  void initState() {
    super.initState();
    _dateAndTimeController = TextEditingController(
      text: widget.historyForm.dateTimeInput.value?.toLocalString(AppConstants.localDateTimeFormat),
    );
    _exportDateController = TextEditingController(
      text: widget.historyForm.exportDateInput.value?.toLocalString(AppConstants.localDateFormat),
    );
    _etaDateController = TextEditingController(
      text: widget.historyForm.etaInput.value?.toLocalString(AppConstants.localDateFormat),
    );
    _bookingNumberController = TextEditingController(text: widget.historyForm.bookingNumberInput.value);
    _loadingDateController = TextEditingController(
      text: widget.historyForm.loadingDateInput.value?.toLocalString(AppConstants.localDateFormat),
    );
  }

  @override
  void dispose() {
    _dateAndTimeController.dispose();
    _exportDateController.dispose();
    _etaDateController.dispose();
    _bookingNumberController.dispose();
    _loadingDateController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateTime() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365 * 10));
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

  Future<DateTime?> _chooseDate({
    DateTime? initialDate,
  }) async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365 * 10));
    final lastDate = now.add(const Duration(days: 365));

    final dateResult = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    return dateResult;
  }

  Future<void> _chooseExportDate() async {
    final dateResult = await _chooseDate(initialDate: widget.historyForm.exportDateInput.value);
    if (dateResult == null || !mounted) return;

    context.read<ManageLogisticVehicleCubit>().onDeliveryExportDateChanged(widget.index, dateResult);
    _exportDateController.text = dateResult.toLocalString(AppConstants.localDateFormat);
  }

  Future<void> _chooseEtaDate() async {
    final dateResult = await _chooseDate(initialDate: widget.historyForm.etaInput.value);
    if (dateResult == null || !mounted) return;

    context.read<ManageLogisticVehicleCubit>().onDeliveryEtaDateChanged(widget.index, dateResult);
    _etaDateController.text = dateResult.toLocalString(AppConstants.localDateFormat);
  }

  Future<void> _chooseLoadingDate() async {
    final dateResult = await _chooseDate(initialDate: widget.historyForm.loadingDateInput.value);
    if (dateResult == null || !mounted) return;

    context.read<ManageLogisticVehicleCubit>().onDeliveryLoadingDateChanged(widget.index, dateResult);
    _loadingDateController.text = dateResult.toLocalString(AppConstants.localDateFormat);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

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

                  return Column(
                    spacing: Spacing.normal,
                    children: [
                      DropdownButtonFormField(
                        value: statuses.isEmpty ? null : widget.historyForm.statusInput.value,
                        items: List.generate(statuses.length, (index) {
                          final status = statuses[index];
                          return DropdownMenuItem(
                            value: status.id,
                            child: Text(
                              status.name.byLocale(languageCode),
                              softWrap: false,
                              overflow: TextOverflow.fade,
                            ),
                          );
                        }),
                        isExpanded: true,
                        onChanged: (value) {
                          context.read<ManageLogisticVehicleCubit>().onDeliveryStatusChanged(widget.index, value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.statusFieldLabel,
                          errorText: switch (widget.historyForm.statusInput.displayError) {
                            DeliveryStatusInputError.required => localizations.errorStatusRequired,
                            null => null,
                          },
                        ),
                      ),
                      if (widget.historyForm.statusInput.value != null)
                        DropdownButtonFormField(
                          value: statuses.isEmpty ? null : widget.historyForm.statusInput.value,
                          items: List.generate(statuses.length, (index) {
                            final status = statuses[index];
                            return DropdownMenuItem(
                              value: status.id,
                              child: Text(
                                status.statusType?.getLabel(context) ?? '-',
                                softWrap: false,
                                overflow: TextOverflow.fade,
                                style: TextStyle(color: colorScheme.onSurface),
                              ),
                            );
                          }),
                          isExpanded: true,
                          onChanged: null,
                          decoration: InputDecoration(labelText: localizations.statusTypeFieldLabel),
                        ),
                    ],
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
            hintText: localizations.dateTimeFieldHint,
            labelText: localizations.dateAndTimeFieldLabel,
            errorText: switch (widget.historyForm.dateTimeInput.displayError) {
              DeliveryDateTimeInputError.required => localizations.errorDateAndTimeRequired,
              null => null,
            },
            suffixIcon: IconButton(onPressed: _chooseDateTime, icon: const SvgIcon(SvgIcons.calendar)),
          ),
        ),

        TextFormField(
          controller: _exportDateController,
          readOnly: true,
          onTap: _chooseExportDate,
          decoration: InputDecoration(
            hintText: localizations.dateFieldHint,
            labelText: localizations.exportDateFieldLabel,
            errorText: switch (widget.historyForm.exportDateInput.displayError) {
              DeliveryDateInputError.required => localizations.errorExportDateRequired,
              null => null,
            },
            suffixIcon: IconButton(onPressed: _chooseExportDate, icon: const SvgIcon(SvgIcons.calendar)),
          ),
        ),

        TextFormField(
          controller: _etaDateController,
          readOnly: true,
          onTap: _chooseEtaDate,
          decoration: InputDecoration(
            hintText: localizations.dateFieldHint,
            labelText: localizations.etaFieldLabel,
            errorText: switch (widget.historyForm.etaInput.displayError) {
              DeliveryDateInputError.required => localizations.errorEtaRequired,
              null => null,
            },
            suffixIcon: IconButton(onPressed: _chooseEtaDate, icon: const SvgIcon(SvgIcons.calendar)),
          ),
        ),

        TextFormField(
          controller: _bookingNumberController,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9-_+]')),
          ],
          onChanged: (value) =>
              context.read<ManageLogisticVehicleCubit>().onDeliveryBookingNumberChanged(widget.index, value),
          decoration: InputDecoration(
            hintText: localizations.enterBookingNumberFieldHint,
            labelText: localizations.bookingNumberFieldLabel,
            errorText: switch (widget.historyForm.bookingNumberInput.displayError) {
              DeliveryBookingNumberInputError.required => localizations.errorBookingNumberRequired,
              null => null,
            },
          ),
        ),

        TextFormField(
          controller: _loadingDateController,
          readOnly: true,
          onTap: _chooseLoadingDate,
          decoration: InputDecoration(
            hintText: localizations.dateFieldHint,
            labelText: localizations.loadingDateFieldLabel,
            errorText: switch (widget.historyForm.etaInput.displayError) {
              DeliveryDateInputError.required => localizations.errorLoadingDateRequired,
              null => null,
            },
            suffixIcon: IconButton(onPressed: _chooseLoadingDate, icon: const SvgIcon(SvgIcons.calendar)),
          ),
        ),
      ],
    );
  }
}
