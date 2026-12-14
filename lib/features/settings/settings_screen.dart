import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/main_scaffold.dart';
import '../../core/theme/theme_controller.dart';
import '../../repositories/auth_repository.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthRepository>().signOut();
    if (context.mounted) context.go('/');
  }

  Future<void> _deleteAccount(BuildContext context) async {
    try {
      await context.read<AuthRepository>().deleteCurrentAccount();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => MainScaffold(
        title: 'Settings',
        selectedIndex: 4,
        body: ListView(padding: const EdgeInsets.all(16), children: [
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text('Edit profile'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile'),
          ),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Signed in as'),
            subtitle:
                Text(context.watch<AuthRepository>().currentUser?.email ?? ''),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('Notifications'),
            subtitle: Text(
                'In-app requests and messages are available. Push notifications are not configured.'),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Appearance'),
            trailing: DropdownButton<ThemeMode>(
              value: context.watch<ThemeController>().mode,
              onChanged: (mode) {
                if (mode != null) context.read<ThemeController>().setMode(mode);
              },
              items: const [
                DropdownMenuItem(
                    value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
            ),
          ),
          const Divider(height: 28),
          ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () => _logout(context)),
          ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Delete account'),
              subtitle: const Text('Requires secure server-side data cleanup.'),
              onTap: () => _deleteAccount(context)),
        ]),
      );
}
