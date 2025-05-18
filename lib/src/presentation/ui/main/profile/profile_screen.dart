import 'package:flutter/material.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/ui/profile/user_profile_view.dart';
import 'package:melegush/src/utils/utils.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;
    final localizations = context.localizations;

    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppToolbar(
        leading: MainDrawerButton(color: colorScheme.onPrimary),
        title: Text(localizations.myProfileScreenTitle, style: TextStyle(color: colorScheme.onPrimary)),
      ),
      body: const UserProfileView(),
    );
  }
}
