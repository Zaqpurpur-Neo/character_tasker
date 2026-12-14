import 'package:da_art_list/features/categories/category_detail_page.dart';
import 'package:da_art_list/features/categories/category_form_page.dart';
import 'package:da_art_list/features/categories/category_list_page.dart';
import 'package:da_art_list/features/category_types/category_type_page.dart';
import 'package:da_art_list/features/shell/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Simple placeholder page for now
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
        return MainShell(child: child, currentUri: state.uri);
      },
      routes: [
        GoRoute(
          path: '/',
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
              NoTransitionPage(child: const CategoryListPage()),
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
      builder: (context, state) => const CategoryFormPage(),
    ),
    GoRoute(
      path: '/category/:id',
      builder: (context, state) =>
          CategoryDetailPage(categoryId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/category/:id/edit',
      builder: (context, state) =>
          CategoryFormPage(categoryId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/category-types',
      builder: (context, state) => const CategoryTypePage(),
    ),
  ],
);
