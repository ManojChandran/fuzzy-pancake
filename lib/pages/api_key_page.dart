import 'package:flutter/material.dart';

import '../services/api_key_store.dart';
import '../widgets/api_key_panels.dart';

/// Lets the user store, replace or remove their Gemini API key.
class ApiKeyPage extends StatefulWidget {
  const ApiKeyPage({super.key, this.keyStore = const ApiKeyStore()});

  final ApiKeyStore keyStore;

  @override
  State<ApiKeyPage> createState() => _ApiKeyPageState();
}

class _ApiKeyPageState extends State<ApiKeyPage> {
  final _keyController = TextEditingController();
  bool _hasKey = false;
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
    setState(() => _hasKey = true);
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
    setState(() => _hasKey = false);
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
      appBar: AppBar(title: const Text('AI API Key')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ApiKeyStatusCard(hasKey: _hasKey, onRemove: _confirmRemove),
          const SizedBox(height: 24),
          ApiKeyForm(
            hasKey: _hasKey,
            controller: _keyController,
            obscure: _obscure,
            saving: _saving,
            onToggleObscure: () => setState(() => _obscure = !_obscure),
            onSave: _save,
          ),
          const SizedBox(height: 32),
          const ApiKeyHelpCard(),
        ],
      ),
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
