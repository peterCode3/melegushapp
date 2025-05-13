import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/delivery_status_type_helper.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/delivery_statuses_bloc.dart';
import '../logic/delivery_statuses_event.dart';
import 'logic/manage_delivery_status_cubit.dart';
import 'logic/manage_delivery_status_state.dart';

class ManageLogisticDeliveryStatusScreen extends StatelessWidget {
  const ManageLogisticDeliveryStatusScreen({super.key, this.id, this.data});

  final int? id;
  final LogisticDeliveryStatusData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageLogisticDeliveryStatusState state) async {
    if (state.status case ProgressStatusSuccess<LogisticDeliveryStatusData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.deliveryStatusUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.deliveryStatusCreatedSuccessMessage);
      }
      context.read<LogisticDeliveryStatusBloc>().add(const LogisticsDeliveryStatusPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageLogisticDeliveryStatusCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          logisticRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<ManageLogisticDeliveryStatusCubit, ManageLogisticDeliveryStatusState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageLogisticDeliveryStatusView(),
      ),
    );
  }
}

class _ManageLogisticDeliveryStatusView extends StatelessWidget {
  const _ManageLogisticDeliveryStatusView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final bool isEdit = context.select<ManageLogisticDeliveryStatusCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(isEdit ? localizations.editDeliveryStatusScreenTitle : localizations.newDeliveryStatusScreenTitle),
      ),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageLogisticDeliveryStatusCubit, ManageLogisticDeliveryStatusState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageLogisticDeliveryStatusCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageLogisticDeliveryStatusForm(),
    );
  }
}

class _ManageLogisticDeliveryStatusForm extends StatefulWidget {
  const _ManageLogisticDeliveryStatusForm();

  @override
  State<_ManageLogisticDeliveryStatusForm> createState() => _ManageLogisticDeliveryStatusFormState();
}

class _ManageLogisticDeliveryStatusFormState extends State<_ManageLogisticDeliveryStatusForm> {
  late final TextEditingController _englishNameController;
  late final TextEditingController _russianNameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageLogisticDeliveryStatusCubit>().state;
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
                    ManageLogisticDeliveryStatusCubit,
                    ManageLogisticDeliveryStatusState,
                    LogisticDeliveryStatusNameInput
                  >(
                    selector: (state) => state.englishNameInput,
                    builder: (context, englishNameInput) {
                      return TextFormField(
                        controller: _englishNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged:
                            (value) => context.read<ManageLogisticDeliveryStatusCubit>().onEnglishNameChanged(value),
                        decoration: InputDecoration(
                          labelText: '${localizations.nameFieldLabel} (${Language.english.name})',
                          errorText: switch (englishNameInput.displayError) {
                            LogisticDeliveryStatusNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<
                    ManageLogisticDeliveryStatusCubit,
                    ManageLogisticDeliveryStatusState,
                    LogisticDeliveryStatusNameInput
                  >(
                    selector: (state) => state.russianNameInput,
                    builder: (context, russianNameInput) {
                      return TextFormField(
                        controller: _russianNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged:
                            (value) => context.read<ManageLogisticDeliveryStatusCubit>().onRussianNameChanged(value),
                        decoration: InputDecoration(
                          labelText: '${localizations.nameFieldLabel} (${Language.russian.name})',
                          errorText: switch (russianNameInput.displayError) {
                            LogisticDeliveryStatusNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<
                    ManageLogisticDeliveryStatusCubit,
                    ManageLogisticDeliveryStatusState,
                    LogisticDeliveryStatusTypeInput
                  >(
                    selector: (state) => state.statusTypeInput,
                    builder: (context, statusTypeInput) {
                      return DropdownButtonFormField<String>(
                        value: statusTypeInput.value,
                        items: List.generate(statusTypes.length, (index) {
                          final statusType = statusTypes[index];
                          return DropdownMenuItem<String>(
                            value: statusType,
                            child: Text(DeliveryStatusTypeWrapper(statusType).getLabel(context)),
                          );
                        }),
                        onChanged: (value) {
                          context.read<ManageLogisticDeliveryStatusCubit>().onStatusTypeChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: localizations.statusTypeFieldLabel,
                          hintText: localizations.statusTypeFieldHint,
                          errorText: switch (statusTypeInput.displayError) {
                            LogisticDeliveryStatusTypeInputError.required => localizations.errorStatusTypeIsRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  Builder(
                    builder: (context) {
                      return FileInputField(
                        label: localizations.iconFieldLabel,
                        attachment: context.select<ManageLogisticDeliveryStatusCubit, FileAttachment?>(
                          (cubit) => cubit.state.attachment.value,
                        ),
                        file: context.select<ManageLogisticDeliveryStatusCubit, XFile?>(
                          (cubit) => cubit.state.attachmentFile.value,
                        ),
                        onSelectFile: () => context.read<ManageLogisticDeliveryStatusCubit>().onSelectAttachment(),
                        onRemoveFile: () => context.read<ManageLogisticDeliveryStatusCubit>().onRemoveAttachment(),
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
