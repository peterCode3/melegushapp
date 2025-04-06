import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';

class ManageUserScreen extends StatelessWidget {
  const ManageUserScreen({super.key, this.id, this.userData});

  final int? id;
  final UserData? userData;

  @override
  Widget build(BuildContext context) {
    return const _ManageUserView();
  }
}



class _ManageUserView extends StatelessWidget {
  const _ManageUserView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold();
  }
}

