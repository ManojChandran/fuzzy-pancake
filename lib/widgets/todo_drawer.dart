import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The side menu opened from the hamburger icon.
class TodoDrawer extends StatelessWidget {
  const TodoDrawer({super.key, required this.onOpenApiKey});

  final VoidCallback onOpenApiKey;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.canvas,
      surfaceTintColor: Colors.transparent,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _DrawerHeader(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.key_outlined),
              title: const Text('AI API Key'),
              onTap: () {
                Navigator.pop(context); // close the drawer first
                onOpenApiKey();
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
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Text(
        'Todo',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
