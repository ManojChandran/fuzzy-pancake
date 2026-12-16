import 'package:flutter/material.dart';

import '../models/task_board.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'completion_ring.dart';

/// Top of the main screen: menu button, "Today" with the date, and the
/// completion ring.
class TodayHeader extends StatelessWidget {
  const TodayHeader({
    super.key,
    required this.dateLabel,
    required this.progress,
    required this.onMenu,
  });

  final String dateLabel;
  final TodayProgress progress;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            _MenuButton(onPressed: onMenu),
            const SizedBox(width: AppSpacing.gutterMd),
            _Title(dateLabel: dateLabel),
          ],
        ),
        CompletionRing(progress: progress),
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Open menu and API settings',
      icon: const Icon(Icons.menu, size: 22),
      color: context.colors.onSurfaceVariant,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      padding: EdgeInsets.zero,
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.dateLabel});

  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today',
          style: text.headlineLarge?.copyWith(color: scheme.onSurface),
        ),
        Text(
          dateLabel,
          style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
