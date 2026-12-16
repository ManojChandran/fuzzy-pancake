import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A bar pinned to the bottom of a screen with a text field and a round
/// action button: "capture a task" on the main screen, "reply" in AI chats.
class DockBar extends StatelessWidget {
  const DockBar({
    super.key,
    required this.field,
    required this.actionIcon,
    required this.actionTooltip,
    required this.onAction,
  });

  static const _buttonSize = 44.0;

  final Widget field;
  final IconData actionIcon;
  final String actionTooltip;

  /// Null disables the button.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageMargin,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(child: field),
            const SizedBox(width: AppSpacing.gutterMd),
            IconButton.filled(
              onPressed: onAction,
              tooltip: actionTooltip,
              icon: Icon(actionIcon, size: 22),
              constraints: const BoxConstraints.tightFor(
                width: _buttonSize,
                height: _buttonSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
