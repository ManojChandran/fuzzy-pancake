import 'package:flutter/material.dart';
import '../models/theme_choice.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The Appearance card: a label and a Light / Dark / System switch.
class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key, required this.choice, required this.onSelect});

  final AppThemeChoice choice;
  final ValueChanged<AppThemeChoice> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.gutterMd,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Theme', style: theme.bodyLarge),
                Text(
                  'Paper & Ink',
                  style: theme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            _Segments(choice: choice, onSelect: onSelect),
          ],
        ),
      ),
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({required this.choice, required this.onSelect});

  final AppThemeChoice choice;
  final ValueChanged<AppThemeChoice> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterXs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          for (final option in AppThemeChoice.values)
            Expanded(
              child: _Segment(
                option: option,
                selected: option == choice,
                onTap: () => onSelect(option),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppThemeChoice option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? scheme.surfaceContainerLowest : null,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            option.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
