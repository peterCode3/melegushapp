import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'change_password/change_password_cubit.dart';
import 'change_password/change_password_state.dart';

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
      header: BottomSheetHeader(title: Text(localizations.changePasswordModalTitle)),
      content: const SingleChildScrollView(
        padding: EdgeInsets.all(Spacing.normal),
        child: Form(child: _ChangePasswordForm()),
      ),
      bottom: BottomPersistenceBar(
        constraints: LayoutConstraints.forms,
        maintainBottomViewPadding: false,
        children: [
          BlocSelector<ChangePasswordCubit, ChangePasswordState, bool>(
            selector: (state) => state.isValid,
            builder: (context, isValid) {
              return ElevatedButton(
                style: ElevatedButtonPrimaryStyle(context),
                onPressed: !isValid ? null : () => context.read<ChangePasswordCubit>().onSave(),
                child: Text(localizations.updateButtonLabel),
              );
            },
          ),
        ],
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

class _ChangePasswordForm extends StatefulWidget {
  const _ChangePasswordForm();

  @override
  State<_ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<_ChangePasswordForm> {
  late final TextEditingController _oldPasswordController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  late final FocusNode _oldPasswordFocusNode;
  late final FocusNode _passwordFocusNode;
  late final FocusNode _confirmPasswordFocusNode;

  @override
  void initState() {
    super.initState();
    final state = context.read<ChangePasswordCubit>().state;
    _oldPasswordController = TextEditingController(text: state.oldPasswordInput.value);
    _passwordController = TextEditingController(text: state.passwordInput.value);
    _confirmPasswordController = TextEditingController(text: state.confirmPasswordInput.value);
    _oldPasswordFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
    _confirmPasswordFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _oldPasswordFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return AutofillGroup(
      child: Column(
        spacing: Spacing.normal,
        children: [
          BlocSelector<ChangePasswordCubit, ChangePasswordState, UserPasswordInput>(
            selector: (state) => state.oldPasswordInput,
            builder: (context, oldPasswordInput) {
              return PasswordTextField(
                controller: _oldPasswordController,
                focusNode: _oldPasswordFocusNode,
                textInputAction: TextInputAction.next,
                autofillHints: {AutofillHints.password},
                onChanged: (value) => context.read<ChangePasswordCubit>().onOldPasswordChanged(value),
                onFieldSubmitted: (value) => _passwordFocusNode.requestFocus(),
                hintText: localizations.oldPasswordFieldHint,
                labelText: localizations.oldPasswordFieldLabel,
                errorText: switch (oldPasswordInput.displayError) {
                  UserPasswordInputError.required => localizations.errorOldPasswordRequired,
                  _ => null,
                },
              );
            },
          ),
          BlocSelector<ChangePasswordCubit, ChangePasswordState, PasswordInput>(
            selector: (state) => state.passwordInput,
            builder: (context, passwordInput) {
              return PasswordTextField(
                controller: _passwordController,
                focusNode: _passwordFocusNode,
                textInputAction: TextInputAction.next,
                autofillHints: {AutofillHints.newPassword},
                onChanged: (value) => context.read<ChangePasswordCubit>().onPasswordChanged(value),
                onFieldSubmitted: (value) => _confirmPasswordFocusNode.requestFocus(),
                labelText: localizations.newPasswordFieldLabel,
                hintText: localizations.newPasswordFieldHint,
                errorText: passwordInput.displayError?.getErrorMessage(context),
              );
            },
          ),
          BlocSelector<ChangePasswordCubit, ChangePasswordState, ConfirmPasswordInput>(
            selector: (state) => state.confirmPasswordInput,
            builder: (context, confirmPasswordInput) {
              final passwordValue = context.select<ChangePasswordCubit, String>(
                (value) => value.state.passwordInput.value,
              );

              return PasswordTextField(
                controller: _confirmPasswordController,
                focusNode: _confirmPasswordFocusNode,
                textInputAction: TextInputAction.done,
                onChanged: (value) => context.read<ChangePasswordCubit>().onConfirmPasswordChanged(value),
                onFieldSubmitted: (value) => _confirmPasswordFocusNode.unfocus(),
                labelText: localizations.confirmPasswordFieldLabel,
                hintText: localizations.confirmPasswordFieldHint,
                errorText:
                    confirmPasswordInput.displayError?.getErrorMessage(context) ??
                    (!confirmPasswordInput.isPure
                        ? confirmPasswordInput.compare(passwordValue)?.getErrorMessage(context)
                        : null),
              );
            },
          ),
        ],
      ),
    );
  }
}
