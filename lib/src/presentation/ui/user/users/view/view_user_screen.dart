import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';

class ViewUserScreen extends StatelessWidget {
  const ViewUserScreen({super.key, required this.id, this.userData});

  final int id;
  final UserData? userData;

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}
