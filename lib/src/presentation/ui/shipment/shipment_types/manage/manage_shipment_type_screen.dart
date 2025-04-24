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

import '../logic/shipment_type_bloc.dart';
import '../logic/shipment_type_event.dart';
import 'logic/manage_shipment_type_cubit.dart';
import 'logic/manage_shipment_type_state.dart';

class ManageShipmentTypeScreen extends StatelessWidget {
  const ManageShipmentTypeScreen({super.key, this.id, this.data});

  final int? id;
  final ShipmentTypeData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageShipmentTypeState state) async {
    if (state.status case ProgressStatusSuccess<ShipmentTypeData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.shipmentTypeUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.shipmentTypeCreatedSuccessMessage);
      }
      context.read<ShipmentTypeBloc>().add(const ShipmentTypePageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageShipmentTypeCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          shipmentRepository: RepositoryProvider.of(context),
        )..fetchFormData();
      },
      child: BlocListener<ManageShipmentTypeCubit, ManageShipmentTypeState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageShipmentTypeView(),
      ),
    );
  }
}

class _ManageShipmentTypeView extends StatelessWidget {
  const _ManageShipmentTypeView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final bool isEdit = context.select<ManageShipmentTypeCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(isEdit ? localizations.editShipmentTypeScreenTitle : localizations.newShipmentTypeScreenTitle),
      ),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageShipmentTypeCubit, ManageShipmentTypeState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageShipmentTypeCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageShipmentTypeForm(),
    );
  }
}

class _ManageShipmentTypeForm extends StatefulWidget {
  const _ManageShipmentTypeForm();

  @override
  State<_ManageShipmentTypeForm> createState() => _ManageShipmentTypeFormState();
}

class _ManageShipmentTypeFormState extends State<_ManageShipmentTypeForm> {
  late final TextEditingController _englishNameController;
  late final TextEditingController _russianNameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageShipmentTypeCubit>().state;
    _englishNameController = TextEditingController(text: state.englishNameInput.value);
    _russianNameController = TextEditingController(text: state.russianNameInput.value);
  }

  @override
  void dispose() {
    _englishNameController.dispose();
    _russianNameController.dispose();
    super.dispose();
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
                  BlocSelector<ManageShipmentTypeCubit, ManageShipmentTypeState, ShipmentTypeNameInput>(
                    selector: (state) => state.englishNameInput,
                    builder: (context, englishNameInput) {
                      return TextFormField(
                        controller: _englishNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<ManageShipmentTypeCubit>().onEnglishNameChanged(value),
                        decoration: InputDecoration(
                          labelText: '${localizations.nameFieldLabel} (${Language.english.name})',
                          errorText: switch (englishNameInput.displayError) {
                            ShipmentTypeNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<ManageShipmentTypeCubit, ManageShipmentTypeState, ShipmentTypeNameInput>(
                    selector: (state) => state.russianNameInput,
                    builder: (context, russianNameInput) {
                      return TextFormField(
                        controller: _russianNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<ManageShipmentTypeCubit>().onRussianNameChanged(value),
                        decoration: InputDecoration(
                          labelText: '${localizations.nameFieldLabel} (${Language.russian.name})',
                          errorText: switch (russianNameInput.displayError) {
                            ShipmentTypeNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),

                  Builder(
                    builder: (context) {
                      final types = context.select<ManageShipmentTypeCubit, List<StatusData>>(
                        (cubit) => cubit.state.formData.data?.status ?? [],
                      );
                      final typeInput = context.select<ManageShipmentTypeCubit, ShipmentTypeStatusInput>(
                        (cubit) => cubit.state.initialStatusInput,
                      );

                      return DropdownButtonFormField<int>(
                        value: types.isEmpty ? null : typeInput.value,
                        items: List.generate(types.length, (index) {
                          final type = types[index];
                          return DropdownMenuItem(
                            value: type.id,
                            child: Text(type.name.byLocale(languageCode), softWrap: false, overflow: TextOverflow.fade),
                          );
                        }),
                        onChanged: (value) {
                          if (value != null) {
                            context.read<ManageShipmentTypeCubit>().onInitialStatusChanged(value);
                          }
                        },
                        isExpanded: true,
                        decoration: InputDecoration(
                          hintText: localizations.initialStatusFieldHint,
                          labelText: localizations.initialStatusFieldLabel,
                          suffixIcon:
                              typeInput.value == null
                                  ? null
                                  : IconButton(
                                    onPressed: () {
                                      context.read<ManageShipmentTypeCubit>().onInitialStatusChanged(null);
                                    },
                                    icon: const SvgIcon(SvgIcons.close),
                                  ),
                        ),
                      );
                    },
                  ),

                  Builder(
                    builder: (context) {
                      final types = context.select<ManageShipmentTypeCubit, List<StatusData>>(
                        (cubit) => cubit.state.formData.data?.status ?? [],
                      );
                      final typeInput = context.select<ManageShipmentTypeCubit, ShipmentTypeStatusInput>(
                        (cubit) => cubit.state.completeStatusInput,
                      );

                      return DropdownButtonFormField<int>(
                        value: types.isEmpty ? null : typeInput.value,
                        items: List.generate(types.length, (index) {
                          final type = types[index];
                          return DropdownMenuItem(
                            value: type.id,
                            child: Text(type.name.byLocale(languageCode), softWrap: false, overflow: TextOverflow.fade),
                          );
                        }),
                        onChanged: (value) {
                          if (value != null) {
                            context.read<ManageShipmentTypeCubit>().onCompleteStatusChanged(value);
                          }
                        },
                        isExpanded: true,
                        decoration: InputDecoration(
                          hintText: localizations.completeStatusFieldHint,
                          labelText: localizations.completeStatusFieldLabel,
                          suffixIcon:
                              typeInput.value == null
                                  ? null
                                  : IconButton(
                                    onPressed: () {
                                      context.read<ManageShipmentTypeCubit>().onCompleteStatusChanged(null);
                                    },
                                    icon: const SvgIcon(SvgIcons.close),
                                  ),
                        ),
                      );
                    },
                  ),

                  Builder(
                    builder: (context) {
                      return FileInputField(
                        label: localizations.iconFieldLabel,
                        attachment: context.select<ManageShipmentTypeCubit, FileAttachment?>(
                          (cubit) => cubit.state.icon.value,
                        ),
                        file: context.select<ManageShipmentTypeCubit, XFile?>((cubit) => cubit.state.iconFile.value),
                        onSelectFile: () => context.read<ManageShipmentTypeCubit>().onSelectIcon(),
                        onRemoveFile: () => context.read<ManageShipmentTypeCubit>().onRemoveIcon(),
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
