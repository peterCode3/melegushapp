import 'dart:async';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/finance_invoices_cubit.dart';

class CustomerFinanceView extends StatelessWidget {
  const CustomerFinanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceInvoicesCubit(financeRepository: RepositoryProvider.of(context))..fetchData();
      },
      child: const _FinanceInvoicesView(),
    );
  }
}

class _FinanceInvoicesView extends StatelessWidget {
  const _FinanceInvoicesView();

  @override
  Widget build(BuildContext context) {
    final mediaQueryPadding = context.mediaQueryPadding;

    final data = context.select<FinanceInvoicesCubit, InvoicesStatusCounts?>((cubit) => cubit.state.data);

    final menuItems = [
      _FinanceInvoicesCount(
        count: data?.paid ?? 0,
        label: 'Paid',
        onPressed: () => context.go('/customer/finance/invoices/paid'),
      ),
      _FinanceInvoicesCount(
        count: data?.partiallyPaid ?? 0,
        label: 'Partially Paid',
        onPressed: () => context.go('/customer/finance/invoices/partially-paid'),
      ),
      _FinanceInvoicesCount(
        count: data?.unpaid ?? 0,
        label: 'Unpaid',
        onPressed: () => context.go('/customer/finance/invoices/unpaid'),
      ),
    ];

    return Scaffold(
      appBar: const AppToolbar(title: Text('Finance')),
      body: CustomScrollView(
        slivers: [
          const SliverGap(Spacing.medium),
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: Spacing.normal),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                childAspectRatio: 1.5,
                crossAxisSpacing: Spacing.medium,
                mainAxisSpacing: Spacing.medium,
              ),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                return menuItems[index];
              },
            ),
          ),
          SliverGap(mediaQueryPadding.bottom + Spacing.medium),
        ],
      ),
    );
  }
}

class _FinanceInvoicesCount extends StatefulWidget {
  const _FinanceInvoicesCount({required this.count, required this.label, required this.onPressed});

  final int count;
  final String label;
  final VoidCallback onPressed;

  @override
  State<_FinanceInvoicesCount> createState() => _FinanceInvoicesCountState();
}

class _FinanceInvoicesCountState extends State<_FinanceInvoicesCount> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this);
    if (widget.count > 0) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        if (mounted) _animateToCount();
      });
    }
  }

  @override
  void didUpdateWidget(covariant _FinanceInvoicesCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) {
      Timer.run(_animateToCount);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateToCount() {
    final currentValue = _controller.value;
    final newValue = widget.count;
    Duration duration = Duration(milliseconds: ((currentValue - newValue) * 10).toInt().abs().clamp(300, 3000));
    _controller.animateTo(newValue.toDouble(), duration: duration, curve: Curves.easeIn);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onPressed,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.normal),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: Spacing.small,
            children: [
              Flexible(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Text(
                      _controller.value.round().toString(),
                      style: textTheme.headlineLarge?.copyWith(
                        fontFeatures: [const FontFeature.tabularFigures()],
                        color: colorScheme.primary,
                      ),
                    );
                  },
                ),
              ),
              Text(widget.label, style: textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}
