import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Tells the user whether a Scheduled task can be moved to Today right now.
class SlotBanner extends StatelessWidget {
  const SlotBanner({super.key, required this.freeSlots});

  final int freeSlots;

  bool get _hasSlot => freeSlots > 0;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: _hasSlot
            ? scheme.surfaceContainerLow
            : context.extraColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.base),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          _icon(scheme),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: Text(
              _message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }

  Widget _icon(ColorScheme scheme) => Icon(
    _hasSlot ? Icons.check_circle_outline : Icons.lock_outline,
    size: 18,
    color: _hasSlot ? scheme.onSurfaceVariant : scheme.primary,
  );

  String get _message {
    if (!_hasSlot) return 'Today is full. Complete a task to free a slot.';
    final noun = freeSlots == 1 ? 'slot' : 'slots';
    return 'Today has $freeSlots free $noun. '
        'Move a task up when you are ready.';
  }
}
