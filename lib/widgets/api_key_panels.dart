import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The Gemini API key: its status, and an editor that opens on "Update".
class GeminiKeyCard extends StatelessWidget {
  const GeminiKeyCard({
    super.key,
    required this.hasKey,
    required this.editing,
    required this.controller,
    required this.obscure,
    required this.saving,
    required this.onToggleEditing,
    required this.onToggleObscure,
    required this.onSave,
    required this.onRemove,
  });

  final bool hasKey;
  final bool editing;
  final TextEditingController controller;
  final bool obscure;
  final bool saving;
  final VoidCallback onToggleEditing;
  final VoidCallback onToggleObscure;
  final VoidCallback onSave;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.gutterMd,
          children: [
            _KeyRow(
              hasKey: hasKey,
              editing: editing,
              onToggleEditing: onToggleEditing,
            ),
            if (editing) ...[
              Divider(height: 1, color: scheme.outlineVariant),
              _Editor(
                hasKey: hasKey,
                controller: controller,
                obscure: obscure,
                saving: saving,
                onToggleEditing: onToggleEditing,
                onToggleObscure: onToggleObscure,
                onSave: onSave,
                onRemove: onRemove,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _KeyRow extends StatelessWidget {
  const _KeyRow({
    required this.hasKey,
    required this.editing,
    required this.onToggleEditing,
  });

  final bool hasKey;
  final bool editing;
  final VoidCallback onToggleEditing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final theme = Theme.of(context).textTheme;
    final statusColor = hasKey ? context.extraColors.success : scheme.error;
    return Row(
      spacing: AppSpacing.gutterMd,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.key, size: 18, color: scheme.onTertiaryContainer),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('AI API Key', style: theme.bodyLarge),
              Row(
                spacing: 6,
                children: [
                  Icon(
                    hasKey ? Icons.check_circle : Icons.cancel_outlined,
                    size: 14,
                    color: statusColor,
                  ),
                  Text(
                    hasKey ? 'Saved securely · Active' : 'No key stored',
                    style: theme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: onToggleEditing,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterMd,
            ),
          ),
          child: Text(editing ? 'Close' : (hasKey ? 'Update' : 'Add')),
        ),
      ],
    );
  }
}

class _Editor extends StatelessWidget {
  const _Editor({
    required this.hasKey,
    required this.controller,
    required this.obscure,
    required this.saving,
    required this.onToggleEditing,
    required this.onToggleObscure,
    required this.onSave,
    required this.onRemove,
  });

  final bool hasKey;
  final TextEditingController controller;
  final bool obscure;
  final bool saving;
  final VoidCallback onToggleEditing;
  final VoidCallback onToggleObscure;
  final VoidCallback onSave;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final label = Theme.of(context).textTheme.labelMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gutterSm,
      children: [
        Text(
          'Paste Gemini API Key',
          style: label?.copyWith(color: scheme.onSurfaceVariant),
        ),
        TextField(
          controller: controller,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: false,
          decoration: _fieldDecoration(scheme),
        ),
        Row(
          children: [
            if (hasKey)
              TextButton(
                onPressed: onRemove,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                child: const Text('Remove key'),
              ),
            const Spacer(),
            TextButton(onPressed: onToggleEditing, child: const Text('Cancel')),
            const SizedBox(width: AppSpacing.gutterSm),
            FilledButton(
              onPressed: saving ? null : onSave,
              child: Text(saving ? 'Saving…' : 'Save Key'),
            ),
          ],
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration(ColorScheme scheme) => InputDecoration(
    hintText: 'AIzaSy…',
    filled: true,
    fillColor: scheme.surfaceContainerLow,
    prefixIcon: const Icon(Icons.vpn_key_outlined, size: 18),
    suffixIcon: IconButton(
      tooltip: obscure ? 'Show key' : 'Hide key',
      icon: Icon(
        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 18,
      ),
      onPressed: onToggleObscure,
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.gutterMd),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: scheme.primary),
    ),
  );
}

/// Step-by-step help for getting a Gemini API key.
class ApiKeyHelpCard extends StatelessWidget {
  const ApiKeyHelpCard({super.key});

  static const _steps =
      '1. Go to aistudio.google.com\n'
      '2. Sign in with your Google account\n'
      '3. Click "Get API key" → "Create API key"\n'
      '4. Copy the key and paste it above\n\n'
      'Your key is kept in the platform keychain. It is never logged or sent '
      'anywhere except the Gemini API.';

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final theme = Theme.of(context).textTheme;
    final muted = scheme.onSurfaceVariant;
    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutterLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.gutterSm,
          children: [
            Row(
              spacing: AppSpacing.gutterSm,
              children: [
                Icon(Icons.info_outline, size: 18, color: muted),
                Text(
                  'How to get a key',
                  style: theme.labelMedium?.copyWith(color: muted),
                ),
              ],
            ),
            Text(_steps, style: theme.bodyMedium?.copyWith(color: muted)),
          ],
        ),
      ),
    );
  }
}
