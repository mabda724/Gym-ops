import 'package:flutter/material.dart';
import 'responsive_builder.dart';

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final double mobileBreakpoint;
  final double tabletBreakpoint;
  final double? childAspectRatio;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16,
    this.runSpacing = 16,
    this.mobileBreakpoint = 600,
    this.tabletBreakpoint = 1200,
    this.childAspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        int crossAxisCount;
        double ratio = childAspectRatio ?? 1.0;

        if (width < mobileBreakpoint) {
          crossAxisCount = 1;
        } else if (width < tabletBreakpoint) {
          crossAxisCount = 2;
        } else if (width < 1600) {
          crossAxisCount = 3;
        } else {
          crossAxisCount = 4;
        }

        if (children.length == 1 && crossAxisCount > 1) {
          crossAxisCount = 1;
        }

        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: spacing,
          mainAxisSpacing: runSpacing,
          childAspectRatio: ratio,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: children,
        );
      },
    );
  }
}

class AdaptiveGrid extends StatelessWidget {
  final List<Widget> Function(int crossAxisCount) builder;
  final double mobileBreakpoint;
  final double tabletBreakpoint;

  const AdaptiveGrid({
    super.key,
    required this.builder,
    this.mobileBreakpoint = 600,
    this.tabletBreakpoint = 1200,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        int crossAxisCount;
        if (width < mobileBreakpoint) {
          crossAxisCount = 1;
        } else if (width < tabletBreakpoint) {
          crossAxisCount = 2;
        } else if (width < 1600) {
          crossAxisCount = 3;
        } else {
          crossAxisCount = 4;
        }
        return Column(children: builder(crossAxisCount));
      },
    );
  }
}
