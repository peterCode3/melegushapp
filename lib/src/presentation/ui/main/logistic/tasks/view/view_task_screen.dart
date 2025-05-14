import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/model/logistic/vehicle_task_model.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/task_detail_cubit.dart';

class ViewTaskScreen extends StatelessWidget {
  const ViewTaskScreen({super.key, required this.id, this.taskData});

  final int id;
  final LogisticVehicleTaskData? taskData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return TaskDetailCubit(id: id, taskData: taskData, logisticRepository: RepositoryProvider.of(context))..fetch();
      },
      child: const _TaskInfoView(),
    );
  }
}

class _TaskInfoView extends StatelessWidget {
  const _TaskInfoView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(
        title: Text(localizations.taskInfoScreenTitle),
        actions: [
          IconButton(
            onPressed: () {
              final taskID = context.read<TaskDetailCubit>().id;
              context.push('/logistic/Task/edit/$taskID');
            },
            icon: const SvgIcon(SvgIcons.edit),
          ),
        ],
      ),
      body: const _TaskInfoContentView(),
    );
  }
}

class _TaskInfoContentView extends StatelessWidget {
  const _TaskInfoContentView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    final taskData = context.select<TaskDetailCubit, LogisticVehicleTaskData?>((cubit) => cubit.state.data);
    if (taskData == null) {
      final loading = context.select<TaskDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(taskData.id.toString())),
            InfoTableRow(label: Text(localizations.taskTypeColumnLabel), child: Text(taskData.taskType.name)),
            InfoTableRow(
              label: Text(localizations.vehicleColumnLabel),
              child: Text('${taskData.vehicle.manufacturer} - ${taskData.vehicle.model}'),
            ),
            InfoTableRow(label: Text(localizations.noteColumnLabel), child: Text(taskData.note)),
          ],
        ),
      ),
    );
  }
}
