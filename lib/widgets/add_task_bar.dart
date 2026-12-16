import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/pill_input.dart';
import 'dock_bar.dart';

/// The dock at the bottom of the task screen for capturing a new task.
class AddTaskBar extends StatelessWidget {
  const AddTaskBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final String hintText;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return DockBar(
      actionIcon: Icons.add,
      actionTooltip: 'Add task',
      onAction: onSubmit,
      field: TextField(
        controller: controller,
        onSubmitted: (_) => onSubmit(),
        maxLength: Task.maxTitleLength,
        decoration: pillInputDecoration(
          Theme.of(context).colorScheme,
          hintText: hintText,
        ),
      ),
    );
  }
}
