import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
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
                const Gap(Spacing.xxxLarge),
                Text('Hi, Welcome back', style: textTheme.headlineLarge),
                const Gap(Spacing.xLarge),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Spacing.xSmall,
                  children: [
                    Text('Sign in to Melegush', style: textTheme.titleLarge),
                    LinkText(
                      spans: [
                        const TextSpan(text: 'New user?'),
                        const TextSpan(text: ' '),
                        LinkTextSpan(
                          text: 'contact us instead of "Create an Account"',
                          onPressed: () {},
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
                        return TextFormField(
                          controller: _usernameController,
                          focusNode: _usernameFocusNode,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: {AutofillHints.username},
                          onChanged: (value) => context.read<LoginCubit>().onUsernameChanged(value),
                          onFieldSubmitted: (value) => _passwordFocusNode.requestFocus(),
                          inputFormatters: [FilteringTextInputFormatter.deny(AppConstants.emojiPatternRegExp)],
                          decoration: InputDecoration(
                            hintText: 'Enter your username',
                            labelText: 'Username',
                            errorText: switch (usernameInput.displayError) {
                              UsernameInputError.required => 'Please enter username!',
                              null => null,
                            },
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
                          hintText: 'Enter your password',
                          labelText: 'Password',
                          errorText: switch (passwordInput.displayError) {
                            UserPasswordInputError.required => 'Please enter password!',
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
                          child: const Text('Login'),
                        );
                      },
                    ),
                    const Text.rich(
                      TextSpan(
                        text: 'Forgot your password? Get in touch with the admin',
                        style: TextStyle(fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                      ),
                      textAlign: TextAlign.center,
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
