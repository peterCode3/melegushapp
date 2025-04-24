import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/presentation/ui/user/groups/logic/groups_bloc.dart';
import 'package:melegush/src/presentation/ui/user/groups/logic/groups_event.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/manage_group_cubit.dart';
import 'logic/manage_group_state.dart';

class ManageGroupScreen extends StatelessWidget {
  const ManageGroupScreen({super.key, this.id, this.groupData});

  final int? id;
  final GroupData? groupData;

  Future<void> _onStatusChanged(BuildContext context, ManageGroupState state) async {
    if (state.status case ProgressStatusSuccess<GroupData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.groupUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.groupCreatedSuccessMessage);
      }
      context.read<UserGroupsBloc>().add(const UserGroupsPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageGroupCubit(
          groupId: id,
          groupData: groupData,
          loadingHandler: LoadingDialogHandler(context: context),
          userRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<ManageGroupCubit, ManageGroupState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageGroupView(),
      ),
    );
  }
}

class _ManageGroupView extends StatelessWidget {
  const _ManageGroupView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final bool isEdit = context.select<ManageGroupCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(title: Text(isEdit ? localizations.editGroupScreenTitle : localizations.newGroupScreenTitle)),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageGroupCubit, ManageGroupState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageGroupCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageGroupForm(),
    );
  }
}

class _ManageGroupForm extends StatefulWidget {
  const _ManageGroupForm();

  @override
  State<_ManageGroupForm> createState() => _ManageGroupFormState();
}

class _ManageGroupFormState extends State<_ManageGroupForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageGroupCubit>().state;
    _titleController = TextEditingController(text: state.titleInput.value);
    _nameController = TextEditingController(text: state.nameInput.value);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _nameController.dispose();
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
                  BlocSelector<ManageGroupCubit, ManageGroupState, GroupTitleInput>(
                    selector: (state) => state.titleInput,
                    builder: (context, titleInput) {
                      return TextFormField(
                        controller: _titleController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        onChanged: (value) => context.read<ManageGroupCubit>().onTitleChanged(value),
                        decoration: InputDecoration(
                          hintText: localizations.titleFieldHint,
                          labelText: localizations.titleFieldLabel,
                          errorText: switch (titleInput.displayError) {
                            GroupTitleInputError.required => localizations.errorTitleRequired,
                            _ => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<ManageGroupCubit, ManageGroupState, GroupNameInput>(
                    selector: (state) => state.nameInput,
                    builder: (context, nameInput) {
                      return TextFormField(
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.done,
                        onChanged: (value) => context.read<ManageGroupCubit>().onNameChanged(value),
                        decoration: InputDecoration(
                          hintText: localizations.nameFieldHint,
                          labelText: localizations.nameFieldLabel,
                          errorText: switch (nameInput.displayError) {
                            GroupNameInputError.required => localizations.errorNameRequired,
                            _ => null,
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
