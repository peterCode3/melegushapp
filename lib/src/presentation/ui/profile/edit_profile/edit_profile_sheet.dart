import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/components/components.dart';

class EditProfileSheet extends StatelessWidget {
  const EditProfileSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const BottomSheetLayout(header: BottomSheetHeader(title: Text('Edit Profile')), content: Placeholder());
  }
}
