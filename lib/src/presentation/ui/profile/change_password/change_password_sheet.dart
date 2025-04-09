import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/change_password_cubit.dart';
import 'logic/change_password_state.dart';
import 'widget/change_password_form.dart';

class ChangePasswordSheet extends StatelessWidget {
  const ChangePasswordSheet({super.key});

  Future<void> _onStatusChanged(BuildContext context, ChangePasswordState state) async {
    if (state.status case ProgressStatusSuccess<bool>()) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const _ChangePasswordSuccessSheet(),
      );
      if (context.mounted) {
        context.read<UserProfileBloc>().add(const UserLoggedOut());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ChangePasswordCubit(
          authRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        );
      },
      child: BlocListener<ChangePasswordCubit, ChangePasswordState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ChangePasswordView(),
      ),
    );
  }
}

class _ChangePasswordView extends StatelessWidget {
  const _ChangePasswordView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return BottomSheetLayout(
      header: BottomSheetHeader(title: Text(localizations.changePasswordScreenTitle)),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Center(
          child: ConstrainedBox(
            constraints: LayoutConstraints.forms,
            child: const Card(
              child: Padding(
                padding: EdgeInsets.all(Spacing.normal),
                child: Form(child: ChangePasswordForm()),
              ),
            ),
          ),
        ),
      ),
      bottom: Material(
        color: context.colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          constraints: LayoutConstraints.forms,
          maintainBottomViewPadding: false,
          children: [
            BlocSelector<ChangePasswordCubit, ChangePasswordState, bool>(
              selector: (state) => state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: !isValid ? null : () => context.read<ChangePasswordCubit>().onSave(),
                  child: Text(localizations.saveButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangePasswordSuccessSheet extends StatelessWidget {
  const _ChangePasswordSuccessSheet();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return CustomAlertDialog(
      title: localizations.changePasswordSuccessTitle,
      description: localizations.changePasswordSuccessDescription,
      action: FilledButton(
        style: FilledButtonPrimaryStyle(context),
        onPressed: () => context.navigator.pop(),
        child: Text(localizations.signInAgainButtonLabel),
      ),
    );
  }
}
