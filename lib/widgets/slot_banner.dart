import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Tells the user whether a Scheduled task can be moved to Today right now.
class SlotBanner extends StatelessWidget {
  const SlotBanner({super.key, required this.freeSlots});

  final int freeSlots;

  bool get _hasSlot => freeSlots > 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _hasSlot ? AppColors.fill : AppColors.brandSoft,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            _icon(Theme.of(context).colorScheme),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_message, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _icon(ColorScheme scheme) => Icon(
    _hasSlot ? Icons.check_circle_outline : Icons.lock_outline,
    size: 18,
    color: _hasSlot ? scheme.onSurfaceVariant : AppColors.brand,
  );

  String get _message {
    if (!_hasSlot) return 'Today is full. Complete a task to free a slot.';
    final noun = freeSlots == 1 ? 'slot' : 'slots';
    return 'Today has $freeSlots free $noun. '
        'Move a task up when you are ready.';
  }
}
