import 'package:flutter/material.dart';

import '../models/task_board.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'completion_ring.dart';

/// "Good morning" from 5:00, "Good afternoon" from 12:00, "Good evening" from
/// 17:00 until 5:00 the next morning.
String greetingFor(DateTime now) {
  if (now.hour >= 5 && now.hour < 12) return 'Good morning';
  if (now.hour >= 12 && now.hour < 17) return 'Good afternoon';
  return 'Good evening';
}

/// Top of the main screen: menu button, a greeting with the date, and the
/// completion ring.
class TodayHeader extends StatelessWidget {
  const TodayHeader({
    super.key,
    required this.greeting,
    required this.dateLabel,
    required this.progress,
    required this.onMenu,
  });

  final String greeting;
  final String dateLabel;
  final TodayProgress progress;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              _MenuButton(onPressed: onMenu),
              const SizedBox(width: AppSpacing.gutterMd),
              Expanded(
                child: _Title(greeting: greeting, dateLabel: dateLabel),
              ),
            ],
          ),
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
  const _Title({required this.greeting, required this.dateLabel});

  final String greeting;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
