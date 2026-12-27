import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// The side menu opened from the menu button.
class TodoDrawer extends StatelessWidget {
  const TodoDrawer({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: context.colors.surface,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _DrawerHeader(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context); // close the drawer first
                onOpenSettings();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterXl,
        AppSpacing.pageMargin,
        AppSpacing.gutterLg,
      ),
      child: Row(
        spacing: AppSpacing.gutterMd,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Transform.scale(
              scale: 1.7,
              child: Image.asset(
                'assets/app_icon.png',
                width: 44,
                height: 44,
                semanticLabel: 'OTO logo',
              ),
            ),
          ),
          Text("Let's do", style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
    );
  }
}
