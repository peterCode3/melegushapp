import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/logistic/my_task_model.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/components/svg_icon.dart';
import 'package:melegush/src/presentation/resources/resources.dart';

import 'logic/my_task_detail_cubit.dart';

class ViewMyTaskScreen extends StatelessWidget {
  const ViewMyTaskScreen({super.key, required this.id, this.myTaskData});

  final int id;
  final LogisticMyVehicleTaskData? myTaskData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return MyTaskDetailCubit(id: id, myTaskData: myTaskData, logisticRepository: RepositoryProvider.of(context))
          ..fetch();
      },
      child: const _MyTaskInfoView(),
    );
  }
}

class _MyTaskInfoView extends StatelessWidget {
  const _MyTaskInfoView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppToolbar(
        title: const Text('My Task Info'),
        actions: [
          IconButton(
            onPressed: () {
              final taskID = context.read<MyTaskDetailCubit>().id;
              context.push('/logistic/Task/edit/$taskID');
            },
            icon: const SvgIcon(SvgIcons.edit),
          ),
        ],
      ),
      body: const _MyTaskInfoContentView(),
    );
  }
}

class _MyTaskInfoContentView extends StatelessWidget {
  const _MyTaskInfoContentView();

  @override
  Widget build(BuildContext context) {
    final myTaskData = context.select<MyTaskDetailCubit, LogisticMyVehicleTaskData?>((cubit) => cubit.state.data);
    if (myTaskData == null) {
      final loading = context.select<MyTaskDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: const Text('Id'), child: Text(myTaskData.id.toString())),
            InfoTableRow(label: const Text('Task Type'), child: Text(myTaskData.taskType)),
            InfoTableRow(label: const Text('Vehicle'), child: Text(myTaskData.vehicle)),
            InfoTableRow(label: const Text('Note'), child: Text(myTaskData.note)),
            InfoTableRow(label: const Text('Status'), child: Text(myTaskData.status)),
          ],
        ),
      ),
    );
  }
}
