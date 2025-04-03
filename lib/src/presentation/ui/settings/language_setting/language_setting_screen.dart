import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/localization.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

class LanguageSettingScreen extends StatelessWidget {
  const LanguageSettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    final languageItems = <_LanguageTile>[
      const _LanguageTile(icon: LanguageIcons.english, language: Language.english),
      const _LanguageTile(icon: LanguageIcons.russian, language: Language.russian),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppToolbar(title: Text('Language')),
      body: Builder(
        builder: (context) {
          final mediaQueryPadding = context.mediaQueryPadding;
          return Scrollbar(
            child: CustomScrollView(
              slivers: [
                SliverGap(mediaQueryPadding.top + Spacing.normal),
                SliverMenuList(items: languageItems),
                SliverGap(mediaQueryPadding.bottom + Spacing.normal),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.language, required this.icon});

  final Language language;
  final String icon;

  @override
  Widget build(BuildContext context) {
    bool selected = context.select<LocalizationBloc, bool>((value) => value.state.selectedLanguage == language);

    return MenuTile(
      contentPadding: const EdgeInsetsDirectional.only(start: Spacing.normal, end: Spacing.small),
      onPressed: () {
        if (!selected) {
          context.read<LocalizationBloc>().add(LocalizationUpdated(language: language));
        }
      },
      icon: SvgImageFromAsset(icon, width: 24, fit: BoxFit.contain),
      title: Text(language.name),
      trailing: Checkbox(
        value: selected,
        onChanged: (value) {
          if (value ?? false) {
            context.read<LocalizationBloc>().add(LocalizationUpdated(language: language));
          }
        },
      ),
    );
  }
}
