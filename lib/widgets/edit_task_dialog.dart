import 'package:flutter/material.dart';

import '../models/task.dart';

/// Asks for a new title for a task. Pops with the trimmed title, or null if
/// the user cancels or leaves it empty.
///
/// The dialog owns its [TextEditingController], so the controller is only
/// disposed once the dialog is fully gone from the tree. Disposing it from
/// the caller as soon as the route pops breaks the field while it is still
/// animating out.
class EditTaskDialog extends StatefulWidget {
  const EditTaskDialog({super.key, required this.initialTitle});

  final String initialTitle;

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

class _EditTaskDialogState extends State<EditTaskDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialTitle,
  );

  void _save() {
    final title = _controller.text.trim();
    Navigator.pop(context, title.isEmpty ? null : title);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Task'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: Task.maxTitleLength,
        onSubmitted: (_) => _save(),
        decoration: const InputDecoration(hintText: 'Task title'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
