import 'package:da_art_list/features/shell/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Simple placeholder page for now.
// We use a Scaffold with an AppBar to clearly show the page title.
Widget _placeholderPage(String title) => Scaffold(
  appBar: AppBar(title: Text(title)),
  body: Center(child: Text('Placeholder for $title')),
);

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // --- SHELL ROUTE (Contains the bottom navigation bar) ---
    ShellRoute(
      builder: (context, state, child) {
        // We pass the current URI to the shell so it can highlight the correct tab
        return MainShell(child: child, currentUri: state.uri);
      },
      routes: [
        GoRoute(
          path: '/',
          // NoTransitionPage prevents the default slide animation when switching tabs
          pageBuilder: (context, state) =>
              NoTransitionPage(child: _placeholderPage('Home')),
        ),
        GoRoute(
          path: '/characters',
          pageBuilder: (context, state) =>
              NoTransitionPage(child: _placeholderPage('Characters')),
        ),
        GoRoute(
          path: '/categories',
          pageBuilder: (context, state) =>
              NoTransitionPage(child: _placeholderPage('Categories')),
        ),
        GoRoute(
          path: '/history',
          pageBuilder: (context, state) =>
              NoTransitionPage(child: _placeholderPage('History')),
        ),
      ],
    ),

    // --- ROUTES OUTSIDE THE SHELL (No bottom nav) ---
    GoRoute(
      path: '/character/new',
      builder: (context, state) => _placeholderPage('New Character'),
    ),
    GoRoute(
      path: '/character/:id',
      builder: (context, state) => _placeholderPage('Character Details'),
    ),
    GoRoute(
      path: '/character/:id/edit',
      builder: (context, state) => _placeholderPage('Edit Character'),
    ),
    GoRoute(
      path: '/category/new',
      builder: (context, state) => _placeholderPage('New Category'),
    ),
    GoRoute(
      path: '/category/:id',
      builder: (context, state) => _placeholderPage('Category Details'),
    ),
    GoRoute(
      path: '/category/:id/edit',
      builder: (context, state) => _placeholderPage('Edit Category'),
    ),
    GoRoute(
      path: '/category-types',
      builder: (context, state) => _placeholderPage('Category Types'),
    ),
  ],
);
