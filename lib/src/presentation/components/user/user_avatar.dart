import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/utils/utils.dart';

class UserAvatarView extends StatelessWidget {
  const UserAvatarView({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    final userAvatarUrl = context.select<UserProfileBloc, String?>((value) => value.state.data?.avatar?.file);
    final firstName = context.select<UserProfileBloc, String>((value) => value.state.data?.firstName ?? '');

    return NetworkImageBuilder.circle(
      imageUrl: userAvatarUrl,
      size: size,
      placeholderBuilder: (context) {
        return Material(
          type: MaterialType.circle,
          clipBehavior: Clip.antiAlias,
          color: colorScheme.primaryContainer,
          child: Center(
            child: Text(
              firstName.isEmpty ? '' : firstName.substring(0, 1),
              style: TextStyle(fontSize: size / 2, fontWeight: FontWeight.w700, color: colorScheme.onPrimaryContainer),
              textScaler: TextScaler.noScaling,
            ),
          ),
        );
      },
    );
  }
}
