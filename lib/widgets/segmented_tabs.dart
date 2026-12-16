import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// "Today" and "Scheduled" as a pill-shaped segmented control. It drives the
/// nearest [DefaultTabController].
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({super.key});

  static const _tabHeight = 34.0;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final label = Theme.of(context).textTheme.labelLarge;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterXs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: TabBar(
        indicator: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: label,
        unselectedLabelStyle: label,
        splashBorderRadius: BorderRadius.circular(AppRadius.full),
        tabs: const [
          Tab(height: _tabHeight, text: 'Today'),
          Tab(height: _tabHeight, text: 'Scheduled'),
        ],
      ),
    );
  }
}
