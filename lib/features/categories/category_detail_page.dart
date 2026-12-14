import 'dart:io';

import 'package:da_art_list/data/models/category.dart';
import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CategoryDetailPage extends StatelessWidget {
  final String categoryId;

  const CategoryDetailPage({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final catRepo = context.watch<CategoryRepository>();
    final category = catRepo.getById(categoryId);

    if (category == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Category not found')),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Banner image
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/category/$categoryId/edit'),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _deleteCategory(context, category),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: category.bannerImagePath != null
                  ? Image.file(
                      File(category.bannerImagePath!),
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                    ),
            ),
          ),

          // Category info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon overlapping the banner
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.surface,
                            width: 4,
                          ),
                        ),
                        child: ClipOval(
                          child: category.imagePath != null
                              ? Image.file(
                                  File(category.imagePath!),
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                                  child: Icon(
                                    Icons.folder,
                                    size: 48,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.3),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Name
                  Text(
                    category.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),

                  // Type name
                  _CategoryTypeLabel(categoryTypeId: category.categoryTypeId),
                ],
              ),
            ),
          ),

          // Characters list
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Characters',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),

          _CharactersList(categoryId: categoryId),
        ],
      ),
    );
  }

  Future<void> _deleteCategory(BuildContext context, Category category) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Category',
      message: 'Are you sure you want to delete "${category.name}"?',
      confirmText: 'Delete',
    );

    if (!confirmed) return;

    final repo = context.read<CategoryRepository>();
    final error = await repo.delete(category.id);
    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    } else {
      context.pop();
    }
  }
}

class _CategoryTypeLabel extends StatelessWidget {
  final String categoryTypeId;

  const _CategoryTypeLabel({required this.categoryTypeId});

  @override
  Widget build(BuildContext context) {
    final typeRepo = context.watch<CategoryTypeRepository>();
    final type = typeRepo.getById(categoryTypeId);

    return Text(
      type?.name ?? 'Unknown Type',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      ),
    );
  }
}

class _CharactersList extends StatelessWidget {
  final String categoryId;

  const _CharactersList({required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final charRepo = context.watch<CharacterRepository>();

    return ValueListenableBuilder(
      valueListenable: charRepo.listenable,
      builder: (context, box, _) {
        final characters = charRepo.getByCategory(categoryId);

        if (characters.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: EmptyState(
                icon: Icons.people_outline,
                message: 'No characters yet.\nTap + to add one.',
              ),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final character = characters[index];
            return _CharacterTile(character: character);
          }, childCount: characters.length),
        );
      },
    );
  }
}

class _CharacterTile extends StatelessWidget {
  final Character character;

  const _CharacterTile({required this.character});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: FileImage(File(character.imagePath)),
      ),
      title: Text(character.name),
      subtitle: Text(
        character.state.name.toUpperCase(),
        style: TextStyle(
          color: _getStateColor(context, character.state),
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: () => context.push('/character/${character.id}'),
    );
  }

  Color _getStateColor(BuildContext context, state) {
    switch (state) {
      case CharacterState.todo:
        return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
      case CharacterState.progress:
        return Theme.of(context).colorScheme.primary;
      case CharacterState.done:
        return Theme.of(context).colorScheme.tertiary;
      default:
        return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    }
  }
}
