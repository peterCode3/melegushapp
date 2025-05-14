import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';

import '../../main/dashboard/logic/dashboard_bloc.dart';
import '../../main/dashboard/logic/dashboard_event.dart';

class CustomerDashboardView extends StatelessWidget {
  const CustomerDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return DashboardBloc(dashboardRepository: RepositoryProvider.of(context))..add(const DashboardFetch());
      },
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: AppToolbar(
        leadingSpacing: Spacing.normal,
        titleSpacing: Spacing.normal,
        centerTitle: false,
        leading: const UserAvatarView(),
        title: Builder(
          builder: (context) {
            final ThemeData(:colorScheme, :textTheme) = context.theme;

            final now = DateTime.now();
            final String greetings = switch (now.hour) {
              > 6 => 'Good Morning',
              > 12 => 'Good Afternoon',
              > 17 => 'Good Evening',
              _ => 'Good Night',
            };

            final fullName = context.select<UserProfileBloc, String?>((bloc) => bloc.state.data?.fullName);

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.xSmall,
              children: [
                Text('Hi ${fullName ?? ""}', style: TextStyle(color: colorScheme.onPrimary)),
                Text(greetings, style: textTheme.bodySmall?.copyWith(color: colorScheme.onPrimary.withAlpha(180))),
              ],
            );
          },
        ),
      ),
      body: Builder(
        builder: (context) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(top: 0, left: 0, right: 0, child: _HeaderDecoration(scrollController: _controller)),
              Positioned.fill(
                top: context.mediaQueryPadding.top,
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: _DashboardContentView(scrollController: _controller),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeaderDecoration extends StatefulWidget {
  const _HeaderDecoration({this.scrollController});

  final ScrollController? scrollController;

  @override
  State<_HeaderDecoration> createState() => _HeaderDecorationState();
}

class _HeaderDecorationState extends State<_HeaderDecoration> {
  final ValueNotifier<double> _heightNotifier = ValueNotifier(120);
  ScrollController? _effectiveScrollController;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scrollController = widget.scrollController ?? PrimaryScrollController.of(context);
    if (scrollController != _effectiveScrollController) {
      _setScrollController(scrollController);
    }
  }

  @override
  void didUpdateWidget(covariant _HeaderDecoration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scrollController != oldWidget.scrollController) {
      final scrollController = widget.scrollController ?? PrimaryScrollController.of(context);
      if (scrollController != _effectiveScrollController) {
        _setScrollController(scrollController);
      }
    }
  }

  @override
  void dispose() {
    _effectiveScrollController?.removeListener(_scrollListener);
    _heightNotifier.dispose();
    super.dispose();
  }

  void _setScrollController(ScrollController controller) {
    _effectiveScrollController = controller;
    _effectiveScrollController?.addListener(_scrollListener);
    _scrollListener();
  }

  void _scrollListener() {
    final scrollOffset =
        _effectiveScrollController?.hasClients ?? false
            ? _effectiveScrollController?.offset ?? 0
            : _effectiveScrollController?.initialScrollOffset ?? 0;

    _heightNotifier.value = scrollOffset > 120 ? 0 : 120.0 - scrollOffset;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;

    return ValueListenableBuilder(
      valueListenable: _heightNotifier,
      builder: (context, height, child) {
        final effectiveHeight = context.mediaQueryPadding.top + height;
        return SizedBox(height: effectiveHeight, child: child!);
      },
      child: Material(
        color: colorScheme.primary,
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                PositionedDirectional(
                  top: 0,
                  start: constraints.maxWidth - 180,
                  child: const SvgImageFromAsset(
                    VectorImages.headerDecoration,
                    alignment: Alignment(0.5, 0),
                    width: 240,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DashboardContentView extends StatelessWidget {
  const _DashboardContentView({this.scrollController});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final data = context.select<DashboardBloc, DashboardData?>((bloc) => bloc.state.data);
    if (data == null) {
      final loading = context.select<DashboardBloc, bool>((bloc) => bloc.state.loading);
      if (loading) {
        return const Center(child: LoadingIndicator());
      }
      return const SizedBox.shrink();
    }

    final localizations = context.localizations;

    return RefreshIndicator(
      onRefresh: () {
        context.read<DashboardBloc>().add(const DashboardFetch());
        return Future.value();
      },
      child: CustomScrollView(
        controller: scrollController,
        slivers: [
          const SliverGap(Spacing.normal),
          const SliverSafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: Spacing.normal),
            sliver: SliverToBoxAdapter(child: _QuickMenuCard()),
          ),
          const SliverGap(Spacing.normal),
          const SliverSafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: Spacing.normal),
            sliver: SliverToBoxAdapter(child: _StatisticsCard()),
          ),
          SliverGap(Spacing.normal + context.mediaQueryPadding.bottom),
        ],
      ),
    );
  }
}

class _QuickMenuCard extends StatelessWidget {
  const _QuickMenuCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: Shapes.medium,
      elevation: 4,
      child: Column(children: [ListTile(onTap: () => context.push("/customer/tasks"), title: Text("Quick Menus"))]),
    );
  }
}

class _StatisticsCard extends StatelessWidget {
  const _StatisticsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: Shapes.medium,
      elevation: 4,
      child: const Column(children: [ListTile(title: Text("Statistics"))]),
    );
  }
}
