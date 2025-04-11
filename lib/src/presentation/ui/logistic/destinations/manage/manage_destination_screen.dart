import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/destination_bloc.dart';
import '../logic/destination_event.dart';
import 'logic/manage_destination_cubit.dart';
import 'logic/manage_destination_state.dart';

class ManageLogisticDestinationScreen extends StatelessWidget {
  const ManageLogisticDestinationScreen({super.key, this.id, this.data});

  final int? id;
  final LogisticDestinationData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageLogisticDestinationState state) async {
    if (state.status case ProgressStatusSuccess<LogisticDestinationData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: 'Destination updated successfully!');
      } else {
        showSuccessMessage(context: context, content: 'Destination created successfully!');
      }
      context.read<LogisticDestinationBloc>().add(const LogisticsDestinationPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageLogisticDestinationCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          logisticRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<ManageLogisticDestinationCubit, ManageLogisticDestinationState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageLogisticDestinationView(),
      ),
    );
  }
}

class _ManageLogisticDestinationView extends StatelessWidget {
  const _ManageLogisticDestinationView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final bool isEdit = context.select<ManageLogisticDestinationCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(title: Text(isEdit ? 'Edit Destination' : 'New Destination')),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageLogisticDestinationCubit, ManageLogisticDestinationState, bool>(
              selector: (state) {
                return !state.isPure && state.isValid && (state.attachment.hasValue || state.attachmentFile.hasValue);
              },
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageLogisticDestinationCubit>().save() : null,
                  child: Text(isEdit ? 'Save' : 'Create'),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageLogisticDestinationForm(),
    );
  }
}

class _ManageLogisticDestinationForm extends StatefulWidget {
  const _ManageLogisticDestinationForm();

  @override
  State<_ManageLogisticDestinationForm> createState() => _ManageLogisticDestinationFormState();
}

class _ManageLogisticDestinationFormState extends State<_ManageLogisticDestinationForm> {
  late final TextEditingController _englishCountryController;
  late final TextEditingController _russianCountryController;
  late final TextEditingController _englishCityController;
  late final TextEditingController _russianCityController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageLogisticDestinationCubit>().state;
    _englishCountryController = TextEditingController(text: state.englishCountryInput.value);
    _russianCountryController = TextEditingController(text: state.russianCountryInput.value);
    _englishCityController = TextEditingController(text: state.englishCityInput.value);
    _russianCityController = TextEditingController(text: state.russianCityInput.value);
  }

  @override
  void dispose() {
    _englishCountryController.dispose();
    _russianCountryController.dispose();
    _englishCityController.dispose();
    _russianCityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                    ManageLogisticDestinationCubit,
                    ManageLogisticDestinationState,
                    LogisticDestinationCountryInput
                  >(
                    selector: (state) => state.englishCountryInput,
                    builder: (context, englishCountryInput) {
                      return TextFormField(
                        controller: _englishCountryController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged:
                            (value) => context.read<ManageLogisticDestinationCubit>().onEnglishCountryChanged(value),
                        decoration: InputDecoration(
                          labelText: 'Country (${Language.english.name})',
                          errorText: switch (englishCountryInput.displayError) {
                            LogisticDestinationCountryInputError.required => 'Country is required!',
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<
                    ManageLogisticDestinationCubit,
                    ManageLogisticDestinationState,
                    LogisticDestinationCountryInput
                  >(
                    selector: (state) => state.russianCountryInput,
                    builder: (context, russianCountryInput) {
                      return TextFormField(
                        controller: _russianCountryController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged:
                            (value) => context.read<ManageLogisticDestinationCubit>().onRussianCountryChanged(value),
                        decoration: InputDecoration(
                          labelText: 'Name (${Language.russian.name})',
                          errorText: switch (russianCountryInput.displayError) {
                            LogisticDestinationCountryInputError.required => 'Name is required!',
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<
                    ManageLogisticDestinationCubit,
                    ManageLogisticDestinationState,
                    LogisticDestinationCityInput
                  >(
                    selector: (state) => state.englishCityInput,
                    builder: (context, englishCityInput) {
                      return TextFormField(
                        controller: _englishCityController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<ManageLogisticDestinationCubit>().onEnglishCityChanged(value),
                        decoration: InputDecoration(
                          labelText: 'City (${Language.english.name})',
                          errorText: switch (englishCityInput.displayError) {
                            LogisticDestinationCityInputError.required => 'City is required!',
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<
                    ManageLogisticDestinationCubit,
                    ManageLogisticDestinationState,
                    LogisticDestinationCityInput
                  >(
                    selector: (state) => state.russianCityInput,
                    builder: (context, russianCityInput) {
                      return TextFormField(
                        controller: _russianCityController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<ManageLogisticDestinationCubit>().onRussianCityChanged(value),
                        decoration: InputDecoration(
                          labelText: 'Name (${Language.russian.name})',
                          errorText: switch (russianCityInput.displayError) {
                            LogisticDestinationCityInputError.required => 'Name is required!',
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  Builder(
                    builder: (context) {
                      return FileInputField(
                        label: 'Icon',
                        attachment: context.select<ManageLogisticDestinationCubit, FileAttachment?>(
                          (cubit) => cubit.state.attachment.value,
                        ),
                        file: context.select<ManageLogisticDestinationCubit, XFile?>(
                          (cubit) => cubit.state.attachmentFile.value,
                        ),
                        onSelectFile: () => context.read<ManageLogisticDestinationCubit>().onSelectAttachment(),
                        onRemoveFile: () => context.read<ManageLogisticDestinationCubit>().onRemoveAttachment(),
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
