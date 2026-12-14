import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  final Uri currentUri;

  const MainShell({super.key, required this.child, required this.currentUri});

  // Determines which tab should be highlighted based on the current route
  int _calculateSelectedIndex(BuildContext context) {
    final location = currentUri.path;
    if (location == '/') return 0;
    if (location.startsWith('/characters')) return 1;
    if (location.startsWith('/categories')) return 2;
    if (location.startsWith('/history')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(context),
        onDestinationSelected: (index) {
          // context.go() replaces the current route instead of pushing a new one,
          // which is the correct behavior for bottom navigation tabs.
          switch (index) {
            case 0:
              context.go('/');
              break;
            case 1:
              context.go('/characters');
              break;
            case 2:
              context.go('/categories');
              break;
            case 3:
              context.go('/history');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Characters',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
