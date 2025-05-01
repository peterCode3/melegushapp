import 'dart:async';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/utils/utils.dart';

class DashboardCard extends StatefulWidget {
  const DashboardCard({super.key, required this.count, required this.label, required this.unit});

  final int count;
  final String unit;
  final String label;

  @override
  State<DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<DashboardCard> with SingleTickerProviderStateMixin {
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
  void didUpdateWidget(covariant DashboardCard oldWidget) {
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
      color: colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(Spacing.normal),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.small,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: _controller.value.round().toString(),
                            style: textTheme.headlineLarge?.copyWith(
                              fontFeatures: [const FontFeature.tabularFigures()],
                            ),
                          ),
                          const TextSpan(text: ' '),
                          TextSpan(
                            text: widget.unit,
                            style: textTheme.titleMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            Text(widget.label, style: textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
