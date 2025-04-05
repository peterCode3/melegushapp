import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/components/svg_icon.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/users_bloc.dart';
import 'logic/users_event.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return UsersBloc(userRepository: RepositoryProvider.of(context))..add(const UsersFetch());
      },
      child: const _UsersView(),
    );
  }
}

class _UsersView extends StatelessWidget {
  const _UsersView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<UsersBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton(), title: Text('Users')),
      body: const _UsersContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _UsersContentView extends StatelessWidget {
  const _UsersContentView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :extension) = context.theme;
    final statusColor = extension<StatusColor>()!;
    final data = context.select<UsersBloc, List<UserData>>((bloc) => bloc.state.data);
    final loading = context.select<UsersBloc, bool>((bloc) => bloc.state.loading);

    return SafeArea(
      minimum: const EdgeInsets.all(Spacing.small),
      child: PaginationDataTable(
        columns: [
          const PaginationDataColumn(label: 'Id'),
          const PaginationDataColumn(label: 'Name'),
          const PaginationDataColumn(label: 'Username'),
          const PaginationDataColumn(label: 'Status'),
          const PaginationDataColumn(label: 'Actions'),
        ],
        rows: List.generate(data.length, (index) {
          return PaginationDataRow(
            children: [
              PaginationDataCell(child: Text(data[index].id.toString(), style: textTheme.titleSmall)),
              PaginationDataCell(label: data[index].fullName),
              PaginationDataCell(label: data[index].username),
              PaginationDataCell(
                child: Text(
                  data[index].isActive ? 'Active' : 'Not Active',
                  style: textTheme.labelLarge?.copyWith(
                    color: data[index].isActive ? statusColor.success : statusColor.pending,
                  ),
                ),
              ),
              PaginationDataCell(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      style: IconButton.styleFrom(
                        foregroundColor: colorScheme.onPrimaryContainer,
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {},
                      icon: const SvgIcon(SvgIcons.eye),
                    ),
                    IconButton(
                      style: IconButton.styleFrom(
                        foregroundColor: colorScheme.secondary,
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {},
                      icon: const SvgIcon(SvgIcons.edit),
                    ),
                    IconButton(
                      style: IconButton.styleFrom(
                        foregroundColor: colorScheme.error,
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {},
                      icon: const SvgIcon(SvgIcons.delete),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
        loading: loading,
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<UsersBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<UsersBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) => context.read<UsersBloc>().add(UsersPageChanged(page: page)),
      onPreviousPage: () => context.read<UsersBloc>().add(const UsersPreviousPage()),
      onNextPage: () => context.read<UsersBloc>().add(const UsersNextPage()),
    );
  }
}
