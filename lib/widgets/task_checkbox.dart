import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The round "mark complete" button on a task card.
///
/// Open tasks show an empty ring (in the brand colour when [emphasized]);
/// finished tasks show a green disc with a tick.
class TaskCheckbox extends StatelessWidget {
  const TaskCheckbox({
    super.key,
    required this.done,
    required this.emphasized,
    required this.taskTitle,
    required this.onTap,
  });

  static const _size = 20.0;
  static const _touchPadding = 4.0;

  final bool done;
  final bool emphasized;
  final String taskTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: done,
      label: 'Mark $taskTitle complete',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(_touchPadding),
          child: done ? _doneDisc(context) : _openRing(context),
        ),
      ),
    );
  }

  Widget _openRing(BuildContext context) {
    final scheme = context.colors;
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: emphasized ? scheme.primary : scheme.outline,
          width: 2,
        ),
      ),
    );
  }

  Widget _doneDisc(BuildContext context) {
    final extra = context.extraColors;
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: extra.success),
      child: Icon(Icons.check, size: 14, color: extra.onSuccess),
    );
  }
}
