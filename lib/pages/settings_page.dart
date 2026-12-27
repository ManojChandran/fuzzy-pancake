import 'package:flutter/material.dart';
import '../services/api_key_store.dart';
import '../services/theme_controller.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/api_key_panels.dart';
import '../widgets/page_header.dart';
import '../widgets/theme_picker.dart';

/// App settings: the Gemini API key.
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.themeController,
    this.keyStore = const ApiKeyStore(),
  });

  final ThemeController themeController;
  final ApiKeyStore keyStore;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _keyController = TextEditingController();
  bool _hasKey = false;
  bool _editing = false;
  bool _obscure = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    final hasKey = await _attempt(widget.keyStore.exists) ?? false;
    if (mounted) setState(() => _hasKey = hasKey);
  }

  void _toggleEditing() {
    _keyController.clear();
    setState(() {
      _editing = !_editing;
      _obscure = true;
    });
  }

  Future<void> _save() async {
    final key = _keyController.text.trim();
    if (key.isEmpty) return;
    setState(() => _saving = true);
    final saved = await _attempt(() async {
      await widget.keyStore.save(key);
      return true;
    });
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved != true) {
      _notify('Could not save the key. Please try again.');
      return;
    }
    _keyController.clear();
    setState(() {
      _hasKey = true;
      _editing = false;
    });
    _notify('API key saved securely.');
  }

  Future<void> _confirmRemove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _RemoveKeyDialog(),
    );
    if (confirmed != true) return;
    final removed = await _attempt(() async {
      await widget.keyStore.clear();
      return true;
    });
    if (!mounted) return;
    if (removed != true) {
      _notify('Could not remove the key.');
      return;
    }
    setState(() {
      _hasKey = false;
      _editing = false;
    });
    _notify('API key removed.');
  }

  /// Runs a secure-storage call; a failure is logged and returns null.
  Future<T?> _attempt<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on Exception catch (e) {
      debugPrint('Secure storage failed: $e');
      return null;
    }
  }

  void _notify(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: 'Settings'),
            Expanded(child: _content()),
          ],
        ),
      ),
    );
  }

  Widget _content() => ListView(
    padding: const EdgeInsets.all(AppSpacing.pageMargin),
    children: [
      const _SectionTitle(title: 'Gemini AI', trailing: 'Keychain'),
      const SizedBox(height: AppSpacing.gutterMd),
      GeminiKeyCard(
        hasKey: _hasKey,
        editing: _editing,
        controller: _keyController,
        obscure: _obscure,
        saving: _saving,
        onToggleEditing: _toggleEditing,
        onToggleObscure: () => setState(() => _obscure = !_obscure),
        onSave: _save,
        onRemove: _confirmRemove,
      ),
      if (_editing) ...[
        const SizedBox(height: AppSpacing.gutterLg),
        const ApiKeyHelpCard(),
      ],
      const SizedBox(height: AppSpacing.gutterXl),
      const _SectionTitle(title: 'Appearance'),
      const SizedBox(height: AppSpacing.gutterMd),
      ListenableBuilder(
        listenable: widget.themeController,
        builder: (_, _) => ThemePicker(
          choice: widget.themeController.choice,
          onSelect: widget.themeController.select,
        ),
      ),
      const SizedBox(height: AppSpacing.section),
      Text(
        "Let's do · Powered by Google Gemini",
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: theme.titleMedium),
        if (trailing != null)
          Text(
            trailing!,
            style: theme.labelMedium?.copyWith(color: context.colors.tertiary),
          ),
      ],
    );
  }
}

class _RemoveKeyDialog extends StatelessWidget {
  const _RemoveKeyDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Remove API Key'),
      content: const Text('This will delete the stored key.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Remove'),
        ),
      ],
    );
  }
}
