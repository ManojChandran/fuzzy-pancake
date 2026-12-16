import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Says whether an API key is stored, and offers to remove it.
class ApiKeyStatusCard extends StatelessWidget {
  const ApiKeyStatusCard({
    super.key,
    required this.hasKey,
    required this.onRemove,
  });

  final bool hasKey;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              hasKey ? Icons.check_circle : Icons.cancel_outlined,
              color: hasKey ? context.extraColors.success : scheme.error,
            ),
            const SizedBox(width: 12),
            Text(
              hasKey ? 'Gemini API key is stored' : 'No API key stored',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            if (hasKey) ...[const Spacer(), _removeButton(scheme)],
          ],
        ),
      ),
    );
  }

  Widget _removeButton(ColorScheme scheme) => TextButton.icon(
    onPressed: onRemove,
    icon: const Icon(Icons.delete_outline),
    label: const Text('Remove'),
    style: TextButton.styleFrom(foregroundColor: scheme.error),
  );
}

/// The heading, explanation, key field and save button.
class ApiKeyForm extends StatelessWidget {
  const ApiKeyForm({
    super.key,
    required this.hasKey,
    required this.controller,
    required this.obscure,
    required this.saving,
    required this.onToggleObscure,
    required this.onSave,
  });

  final bool hasKey;
  final TextEditingController controller;
  final bool obscure;
  final bool saving;
  final VoidCallback onToggleObscure;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hasKey ? 'Replace API Key' : 'Enter API Key',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Your key is stored using the platform secure keychain. It is never '
          'logged or transmitted anywhere except directly to the Gemini API.',
          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        _keyField(),
        const SizedBox(height: 12),
        _saveButton(),
      ],
    );
  }

  Widget _keyField() => TextField(
    controller: controller,
    obscureText: obscure,
    decoration: InputDecoration(
      labelText: 'Gemini API Key',
      hintText: 'AIza…',
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      suffixIcon: IconButton(
        icon: Icon(
          obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: onToggleObscure,
      ),
    ),
  );

  Widget _saveButton() => FilledButton.icon(
    onPressed: saving ? null : onSave,
    icon: saving
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.save_outlined),
    label: Text(saving ? 'Saving…' : 'Save Key'),
  );
}

/// Step-by-step help for getting a Gemini API key.
class ApiKeyHelpCard extends StatelessWidget {
  const ApiKeyHelpCard({super.key});

  static const _steps =
      '1. Go to aistudio.google.com\n'
      '2. Sign in with your Google account\n'
      '3. Click "Get API key" → "Create API key"\n'
      '4. Copy the key and paste it above';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    return Card(
      color: scheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: muted),
                const SizedBox(width: 8),
                Text(
                  'How to get a key',
                  style: TextStyle(fontWeight: FontWeight.w600, color: muted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(_steps, style: TextStyle(fontSize: 13, color: muted)),
          ],
        ),
      ),
    );
  }
}
