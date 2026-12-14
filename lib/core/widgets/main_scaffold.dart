import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainScaffold extends StatelessWidget {
  const MainScaffold({
    required this.title,
    required this.selectedIndex,
    required this.body,
    this.actions = const [],
    super.key,
  });

  final String title;
  final int selectedIndex;
  final Widget body;
  final List<Widget> actions;

  static const _destinations = [
    (Icons.home_outlined, 'Home', '/home'),
    (Icons.explore_outlined, 'Discover', '/nearby'),
    (Icons.chat_bubble_outline, 'Chat', '/chat'),
    (Icons.event_note_outlined, 'Requests', '/requests'),
    (Icons.settings_outlined, 'Settings', '/settings'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        body: SafeArea(child: body),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) => context.go(_destinations[index].$3),
          destinations: [
            for (final item in _destinations)
              NavigationDestination(icon: Icon(item.$1), label: item.$2),
          ],
        ),
      );
}