import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/login_cubit.dart';
import 'logic/login_state.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  void _onStatusChanged(BuildContext context, LoginState state) {
    if (state.status case ProgressStatusSuccess<UserProfileData>(result: UserProfileData userData)) {
      context.read<UserProfileBloc>().add(UserLoggedIn(userData));
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LoginCubit(
          authRepository: RepositoryProvider.of(context),
          commonRepository: RepositoryProvider.of(context),
          loadingHandler: LoadingDialogHandler(context: context),
        );
      },
      child: BlocListener<LoginCubit, LoginState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _AuthView(),
      ),
    );
  }
}

class _AuthView extends StatefulWidget {
  const _AuthView();

  @override
  State<_AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<_AuthView> {
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late final FocusNode _usernameFocusNode;
  late final FocusNode _passwordFocusNode;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    _usernameFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _onLogin() {
    _usernameFocusNode.unfocus();
    _passwordFocusNode.unfocus();

    context.read<LoginCubit>().onLogin();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          minimum: const EdgeInsets.all(Spacing.normal),
          child: CompatConstrainedBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: Spacing.xLarge,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const AppLogo(width: 120),
                    Text(localizations.loginScreenTitle, style: textTheme.headlineLarge, textAlign: TextAlign.center),
                  ],
                ),
                const Gap(Spacing.xLarge),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Spacing.xSmall,
                  children: [
                    Text(localizations.signInInstructions, style: textTheme.titleLarge),
                    LinkText(
                      spans: [
                        TextSpan(text: localizations.newUserLink),
                        const TextSpan(text: ' '),
                        LinkTextSpan(
                          text: localizations.contactAdminToCreateAccountLink,
                          onPressed: () => context.read<LoginCubit>().openContactForm(),
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  spacing: Spacing.normal,
                  children: [
                    BlocSelector<LoginCubit, LoginState, UsernameInput>(
                      selector: (state) => state.usernameInput,
                      builder: (context, usernameInput) {
                        return InputFieldDecoration(
                          labelText: localizations.usernameFieldLabel,
                          child: TextFormField(
                            controller: _usernameController,
                            focusNode: _usernameFocusNode,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: {AutofillHints.username},
                            onChanged: (value) => context.read<LoginCubit>().onUsernameChanged(value),
                            onFieldSubmitted: (value) => _passwordFocusNode.requestFocus(),
                            inputFormatters: [FilteringTextInputFormatter.deny(AppConstants.emojiPatternRegExp)],
                            decoration: InputDecoration(
                              hintText: localizations.usernameFieldHint,
                              errorText: switch (usernameInput.displayError) {
                                UsernameInputError.required => localizations.errorUsernameRequired,
                                null => null,
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    BlocSelector<LoginCubit, LoginState, UserPasswordInput>(
                      selector: (state) => state.passwordInput,
                      builder: (context, passwordInput) {
                        return PasswordTextField(
                          controller: _passwordController,
                          focusNode: _passwordFocusNode,
                          textInputAction: TextInputAction.done,
                          autofillHints: {AutofillHints.password},
                          onChanged: (value) => context.read<LoginCubit>().onPasswordChanged(value),
                          onFieldSubmitted: (value) => _passwordFocusNode.unfocus(),
                          hintText: localizations.passwordFieldHint,
                          labelText: localizations.passwordFieldLabel,
                          errorText: switch (passwordInput.displayError) {
                            UserPasswordInputError.required => localizations.errorPasswordRequired,
                            _ => null,
                          },
                        );
                      },
                    ),
                    BlocSelector<LoginCubit, LoginState, bool>(
                      selector: (state) => state.isValid,
                      builder: (context, isValid) {
                        return ElevatedButton(
                          style: ElevatedButtonPrimaryStyle(context),
                          onPressed: !isValid ? null : _onLogin,
                          child: Text(localizations.loginButtonLabel),
                        );
                      },
                    ),
                    LinkText(
                      textAlign: TextAlign.center,
                      spans: [
                        LinkTextSpan(
                          text: localizations.forgotPasswordLink,
                          style: TextStyle(color: colorScheme.onSurface, decoration: TextDecoration.underline),
                          onPressed: () {
                            context.read<LoginCubit>().openContactForm();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
