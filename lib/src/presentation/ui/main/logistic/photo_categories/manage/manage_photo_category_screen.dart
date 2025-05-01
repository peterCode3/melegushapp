import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/photo_categories_bloc.dart';
import '../logic/photo_categories_event.dart';
import 'logic/manage_photo_category_cubit.dart';
import 'logic/manage_photo_category_state.dart';

class ManageLogisticPhotoCategoryScreen extends StatelessWidget {
  const ManageLogisticPhotoCategoryScreen({super.key, this.id, this.data});

  final int? id;
  final LogisticPhotoCategoryData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageLogisticPhotoCategoryState state) async {
    if (state.status case ProgressStatusSuccess<LogisticPhotoCategoryData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.photoCategoryUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.photoCategoryCreatedSuccessMessage);
      }
      context.read<LogisticPhotoCategoriesBloc>().add(const LogisticsPhotoCategoriesPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageLogisticPhotoCategoryCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          logisticRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<ManageLogisticPhotoCategoryCubit, ManageLogisticPhotoCategoryState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageLogisticPhotoCategoryView(),
      ),
    );
  }
}

class _ManageLogisticPhotoCategoryView extends StatelessWidget {
  const _ManageLogisticPhotoCategoryView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final bool isEdit = context.select<ManageLogisticPhotoCategoryCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(
        title: Text(isEdit ? localizations.editPhotoCategoryScreenTitle : localizations.newPhotoCategoryScreenTitle),
      ),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageLogisticPhotoCategoryCubit, ManageLogisticPhotoCategoryState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageLogisticPhotoCategoryCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageLogisticPhotoCategoryForm(),
    );
  }
}

class _ManageLogisticPhotoCategoryForm extends StatefulWidget {
  const _ManageLogisticPhotoCategoryForm();

  @override
  State<_ManageLogisticPhotoCategoryForm> createState() => _ManageLogisticPhotoCategoryFormState();
}

class _ManageLogisticPhotoCategoryFormState extends State<_ManageLogisticPhotoCategoryForm> {
  late final TextEditingController _englishNameController;
  late final TextEditingController _russianNameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageLogisticPhotoCategoryCubit>().state;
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
                    ManageLogisticPhotoCategoryCubit,
                    ManageLogisticPhotoCategoryState,
                    LogisticPhotoCategoryNameInput
                  >(
                    selector: (state) => state.englishNameInput,
                    builder: (context, englishNameInput) {
                      return TextFormField(
                        controller: _englishNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged:
                            (value) => context.read<ManageLogisticPhotoCategoryCubit>().onEnglishNameChanged(value),
                        decoration: InputDecoration(
                          labelText: '${localizations.nameFieldLabel} (${Language.english.name})',
                          errorText: switch (englishNameInput.displayError) {
                            LogisticPhotoCategoryNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<
                    ManageLogisticPhotoCategoryCubit,
                    ManageLogisticPhotoCategoryState,
                    LogisticPhotoCategoryNameInput
                  >(
                    selector: (state) => state.russianNameInput,
                    builder: (context, russianNameInput) {
                      return TextFormField(
                        controller: _russianNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged:
                            (value) => context.read<ManageLogisticPhotoCategoryCubit>().onRussianNameChanged(value),
                        decoration: InputDecoration(
                          labelText: '${localizations.nameFieldLabel} (${Language.russian.name})',
                          errorText: switch (russianNameInput.displayError) {
                            LogisticPhotoCategoryNameInputError.required => localizations.errorNameRequired,
                            null => null,
                          },
                        ),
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
