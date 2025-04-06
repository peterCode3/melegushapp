import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';

import 'logic/group_detail_cubit.dart';

class ViewGroupScreen extends StatelessWidget {
  const ViewGroupScreen({super.key, required this.id, this.groupData});

  final int id;
  final GroupData? groupData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return GroupDetailCubit(id: id, groupData: groupData, userRepository: RepositoryProvider.of(context))..fetch();
      },
      child: const _GroupInfoView(),
    );
  }
}

class _GroupInfoView extends StatelessWidget {
  const _GroupInfoView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(appBar: AppToolbar(title: Text('Group Info')), body: _GroupInfoContentView());
  }
}

class _GroupInfoContentView extends StatelessWidget {
  const _GroupInfoContentView();

  @override
  Widget build(BuildContext context) {
    final groupData = context.select<GroupDetailCubit, GroupData?>((cubit) => cubit.state.data);
    if (groupData == null) {
      final loading = context.select<GroupDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: const Text('Id'), child: Text(groupData.id.toString())),
            InfoTableRow(label: const Text('Title'), child: Text(groupData.title)),
            InfoTableRow(label: const Text('Name'), child: Text(groupData.name)),
          ],
        ),
      ),
    );
  }
}
