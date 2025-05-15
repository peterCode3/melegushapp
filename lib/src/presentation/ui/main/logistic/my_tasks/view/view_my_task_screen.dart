import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/my_task_detail_cubit.dart';

class ViewMyTaskScreen extends StatelessWidget {
  const ViewMyTaskScreen({super.key, required this.id, this.myTaskData});

  final int id;
  final LogisticVehicleTaskDetail? myTaskData;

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
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(
        title: Text(localizations.myTaskInfoScreenTitle),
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
    final localizations = context.localizations;

    final myTaskData = context.select<MyTaskDetailCubit, LogisticVehicleTaskDetail?>((cubit) => cubit.state.data);
    if (myTaskData == null) {
      final loading = context.select<MyTaskDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: InfoTable(
          children: [
            InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(myTaskData.id.toString())),
            InfoTableRow(
              label: Text(localizations.taskTypeColumnLabel),
              child: Text(myTaskData.taskType.name),
            ),
            InfoTableRow(
              label: Text(localizations.vehicleColumnLabel),
              child: Text('${myTaskData.vehicle.manufacturer} - ${myTaskData.vehicle.model}'),
            ),
            InfoTableRow(label: Text(localizations.noteColumnLabel), child: Text(myTaskData.note)),

            InfoTableRow(label: Text(localizations.statusColumnLabel), child: Text(myTaskData.status.value)),
          ],
        ),
      ),
    );
  }
}
