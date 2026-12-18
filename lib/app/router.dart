import 'package:da_art_list/features/categories/category_detail_page.dart';
import 'package:da_art_list/features/categories/category_form_page.dart';
import 'package:da_art_list/features/categories/category_list_page.dart';
import 'package:da_art_list/features/category_types/category_type_page.dart';
import 'package:da_art_list/features/characters/character_detail_page.dart';
import 'package:da_art_list/features/characters/character_form_page.dart';
import 'package:da_art_list/features/characters/character_list_page.dart';
import 'package:da_art_list/features/history/history_changes_page.dart';
import 'package:da_art_list/features/history/history_page.dart';
import 'package:da_art_list/features/history/history_work_page.dart';
import 'package:da_art_list/features/home/home_page.dart';
import 'package:da_art_list/features/shell/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

Widget _placeholderPage(String title) => Scaffold(
  appBar: AppBar(title: Text(title)),
  body: Center(child: Text('Placeholder for $title')),
);

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          MainShell(currentUri: state.uri, child: child),
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HomePage()),
        ),
        GoRoute(
          path: '/characters',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: CharacterListPage()),
        ),
        GoRoute(
          path: '/categories',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: CategoryListPage()),
        ),
        GoRoute(
          path: '/history',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HistoryPage()),
        ),
      ],
    ),
    GoRoute(
      path: '/character/new',
      builder: (context, state) => const CharacterFormPage(),
    ),
    GoRoute(
      path: '/character/:id',
      builder: (context, state) =>
          CharacterDetailPage(characterId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/character/:id/edit',
      builder: (context, state) =>
          CharacterFormPage(characterId: state.pathParameters['id']),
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
    GoRoute(
      path: '/history/changes',
      builder: (context, state) => const HistoryChangesPage(),
    ),
    GoRoute(
      path: '/history/work',
      builder: (context, state) => const HistoryWorkPage(),
    ),
  ],
);
