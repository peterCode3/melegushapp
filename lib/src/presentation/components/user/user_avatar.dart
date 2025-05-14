import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/utils/utils.dart';

class _UserAvatarPlaceholder extends StatelessWidget {
  const _UserAvatarPlaceholder({required this.nameCharacter, required this.size});

  final String nameCharacter;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Material(
      type: MaterialType.circle,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.primaryContainer,
      child: Center(
        child: Text(
          nameCharacter,
          style: TextStyle(fontSize: size / 2, fontWeight: FontWeight.w700, color: colorScheme.onPrimaryContainer),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}

class UserAvatarView extends StatelessWidget {
  const UserAvatarView({super.key, this.size = 48, this.onPressed});

  final double size;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final userAvatarUrl = context.select<UserProfileBloc, String?>((value) => value.state.data?.avatar?.file);
    final firstName = context.select<UserProfileBloc, String>((value) => value.state.data?.firstName ?? '');

    return NetworkImageBuilder.circle(
      imageUrl: userAvatarUrl,
      size: size,
      onPressed: onPressed,
      placeholderBuilder: (context) {
        return _UserAvatarPlaceholder(nameCharacter: firstName.characters.take(1).toUpperCase().toString(), size: size);
      },
    );
  }
}

class OtherUserAvatarView extends StatelessWidget {
  const OtherUserAvatarView({super.key, this.size = 48, required this.avatarUrl, required this.name});

  final String? avatarUrl;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    return NetworkImageBuilder.circle(
      imageUrl: avatarUrl,
      size: size,
      placeholderBuilder: (context) {
        return _UserAvatarPlaceholder(nameCharacter: name.characters.take(1).toString(), size: size);
      },
    );
  }
}
