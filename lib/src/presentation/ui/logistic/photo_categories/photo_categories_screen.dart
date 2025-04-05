import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/data/model/logistic/photo_category_model.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/presentation/ui/logistic/photo_categories/logic/photo_categories_bloc.dart';
import 'package:melegush/src/presentation/ui/logistic/photo_categories/logic/photo_categories_event.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';

class LogisticPhotoCategoriesScreen extends StatelessWidget {
  const LogisticPhotoCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticPhotoCategoriesBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticPhotoCategoriesFetch());
      },
      child: const _LogisticPhotoCategoriesView(),
    );
  }
}


class _LogisticPhotoCategoriesView extends StatelessWidget {
  const _LogisticPhotoCategoriesView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticPhotoCategoriesBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticPhotoCategoriesContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticPhotoCategoriesContentView extends StatelessWidget {
  const _LogisticPhotoCategoriesContentView();

  @override
  Widget build(BuildContext context) {
    final data = context.select<LogisticPhotoCategoriesBloc, List<LogisticPhotoCategoryData>>((bloc) =>
    bloc.state.data);
    final loading = context.select<LogisticPhotoCategoriesBloc, bool>((bloc) => bloc.state.loading);
    final languageCode = context.locale.languageCode;

    return SafeArea(
      minimum: const EdgeInsets.all(Spacing.small),
      child: PaginationDataTable(
        columns: [
          const PaginationDataColumn(label: 'Id'),
          const PaginationDataColumn(label: 'Name'),
          const PaginationDataColumn(label: 'Actions'),
        ],
        rows: List.generate(data.length, (index) {
          return PaginationDataRow(
            children: [
              PaginationDataCell(child: Text(data[index].id.toString())),
              if (data[index].name != null)
                PaginationDataCell(label: data[index].name!.byLocale(languageCode)),
              const PaginationDataCell(child: Row(mainAxisSize: MainAxisSize.min, children: [])),
            ],
          );
        }),
        loading: loading,
      ),
    );
  }
}

class _LogisticPhotoCategoriesEmptyView extends StatelessWidget {
  const _LogisticPhotoCategoriesEmptyView();

  @override
  Widget build(BuildContext context) {
    final bool loading = context.select<LogisticPhotoCategoriesBloc, bool>((bloc) => bloc.state.loading);
    if (loading) {
      return const Center(child: LoadingIndicator());
    }

    final error = context.select<LogisticPhotoCategoriesBloc, Object?>((bloc) => bloc.state.error);
    if (error != null) {}

    return const SizedBox.shrink();
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticPhotoCategoriesBloc, PageMetadata>((bloc) => bloc.state.metadata);
    final currentPage = context.select<LogisticPhotoCategoriesBloc, int>((bloc) => bloc.state.currentPage);

    return PaginationDataTableFooter(
      totalPages: metadata.totalPages,
      currentPage: currentPage,
      onPageChanged: (page) {
        context.read<LogisticPhotoCategoriesBloc>().add(LogisticsPhotoCategoriesPageChanged(page: page));
      },
      onPreviousPage: () {
        context.read<LogisticPhotoCategoriesBloc>().add(const LogisticsPhotoCategoriesPreviousPage());
      },
      onNextPage: () {
        context.read<LogisticPhotoCategoriesBloc>().add(const LogisticsPhotoCategoriesNextPage());
      },
    );
  }
}