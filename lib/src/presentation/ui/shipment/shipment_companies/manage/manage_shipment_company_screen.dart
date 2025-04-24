import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:cross_file/cross_file.dart';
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

import '../logic/shipment_company_bloc.dart';
import '../logic/shipment_company_event.dart';
import 'logic/manage_shipment_company_cubit.dart';
import 'logic/manage_shipment_company_state.dart';
import 'widgets/shipment_type_sheet.dart';

class ManageShipmentCompanyScreen extends StatelessWidget {
  const ManageShipmentCompanyScreen({super.key, this.id, this.data});

  final int? id;
  final ShipmentCompanyData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageShipmentCompanyState state) async {
    if (state.status case ProgressStatusSuccess<ShipmentCompanyData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.shipmentCompanyUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.shipmentCompanyCreatedSuccessMessage);
      }
      context.read<ShipmentCompanyBloc>().add(const ShipmentCompanyPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageShipmentCompanyCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          shipmentRepository: RepositoryProvider.of(context),
        )..fetchFormData();
      },
      child: BlocListener<ManageShipmentCompanyCubit, ManageShipmentCompanyState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageShipmentCompanyView(),
      ),
    );
  }
}

class _ManageShipmentCompanyView extends StatelessWidget {
  const _ManageShipmentCompanyView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final bool isEdit = context.select<ManageShipmentCompanyCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(
          isEdit ? localizations.editShipmentCompanyScreenTitle : localizations.newShipmentCompanyScreenTitle,
        ),
      ),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageShipmentCompanyCubit, ManageShipmentCompanyState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageShipmentCompanyCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageShipmentCompanyForm(),
    );
  }
}

class _ManageShipmentCompanyForm extends StatefulWidget {
  const _ManageShipmentCompanyForm();

  @override
  State<_ManageShipmentCompanyForm> createState() => _ManageShipmentCompanyFormState();
}

class _ManageShipmentCompanyFormState extends State<_ManageShipmentCompanyForm> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageShipmentCompanyCubit>().state;
    _nameController = TextEditingController(text: state.nameInput.value);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _selectShipmentTypes() async {
    final state = context.read<ManageShipmentCompanyCubit>().state;

    final result = await showCommonBottomSheet<List<ShipmentTypeData>>(
      context: context,
      builder: (context) {
        return ShipmentTypeSelectionSheet(
          shipmentTypes: state.formData.data?.shipmentType ?? [],
          selectedTypes: state.typeInput.value,
        );
      },
    );
    if (result != null && mounted) {
      context.read<ManageShipmentCompanyCubit>().onTypeChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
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
                  BlocSelector<ManageShipmentCompanyCubit, ManageShipmentCompanyState, ShipmentCompanyNameInput>(
                    selector: (state) => state.nameInput,
                    builder: (context, nameInput) {
                      return TextFormField(
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<ManageShipmentCompanyCubit>().onNameChanged(value),
                        decoration: InputDecoration(
                          labelText: localizations.nameFieldLabel,
                          errorText: switch (nameInput.displayError) {
                            ShipmentCompanyNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<ManageShipmentCompanyCubit, ManageShipmentCompanyState, ShipmentTypesInput>(
                    selector: (state) => state.typeInput,
                    builder: (context, typeInput) {
                      return GestureDetector(
                        onTap: _selectShipmentTypes,
                        child: InputDecorator(
                          isEmpty: typeInput.value.isEmpty,
                          decoration: InputDecoration(
                            labelText: localizations.shipmentTypeFieldLabel,
                            hintText: localizations.shipmentTypeFieldHint,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            errorText: switch (typeInput.displayError) {
                              ShipmentTypesInputError.required => localizations.errorShipmentTypeRequired,
                              null => null,
                            },
                          ),
                          child: Wrap(
                            spacing: Spacing.small,
                            runSpacing: Spacing.small,
                            children: List.generate(typeInput.value.length, (index) {
                              final shipmentType = typeInput.value.elementAt(index);
                              return Chip(
                                clipBehavior: Clip.antiAlias,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                label: Text(shipmentType.name.byLocale(languageCode)),
                                deleteIcon: const SvgIcon(SvgIcons.close),
                                onDeleted: () {
                                  context.read<ManageShipmentCompanyCubit>().onTypeRemoved(shipmentType.id);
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
                        attachment: context.select<ManageShipmentCompanyCubit, FileAttachment?>(
                          (cubit) => cubit.state.icon.value,
                        ),
                        file: context.select<ManageShipmentCompanyCubit, XFile?>((cubit) => cubit.state.iconFile.value),
                        onSelectFile: () => context.read<ManageShipmentCompanyCubit>().onSelectIcon(),
                        onRemoveFile: () => context.read<ManageShipmentCompanyCubit>().onRemoveIcon(),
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
