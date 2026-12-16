import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/task_comment.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The latest thing the AI coach said, with a link to the whole thread.
/// Shows nothing when the task has no conversation yet.
class CoachSnippet extends StatelessWidget {
  const CoachSnippet({
    super.key,
    required this.task,
    required this.onOpenThread,
  });

  final Task task;
  final VoidCallback onOpenThread;

  @override
  Widget build(BuildContext context) {
    final comments = task.allComments;
    final lastAi = comments
        .where((c) => c.author == CommentAuthor.ai)
        .lastOrNull;
    if (lastAi == null) return const SizedBox.shrink();
    final scheme = context.colors;
    final theme = Theme.of(context).textTheme;
    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.gutterSm,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'AI Coach Context (${comments.length} messages)',
                  style: theme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                InkWell(
                  onTap: onOpenThread,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Open thread',
                        style: theme.labelMedium?.copyWith(
                          color: scheme.tertiary,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 15,
                        color: scheme.tertiary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text(
              lastAi.text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
