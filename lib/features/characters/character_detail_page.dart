import 'dart:io';

import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CharacterDetailPage extends StatelessWidget {
  final String characterId;

  const CharacterDetailPage({super.key, required this.characterId});

  @override
  Widget build(BuildContext context) {
    final charRepo = context.watch<CharacterRepository>();
    final character = charRepo.getById(characterId);

    if (character == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Character not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(character.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/character/$characterId/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteCharacter(context, character),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Big image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(character.imagePath),
              width: double.infinity,
              height: 300,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 24),

          // Name
          Text(
            character.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),

          // Category (tappable)
          _CategoryLink(categoryId: character.categoryId),
          const SizedBox(height: 16),

          // State badge
          _StateBadge(state: character.state),
          const SizedBox(height: 24),

          // Description
          if (character.description.isNotEmpty) ...[
            Text('Description', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              character.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
          ],

          // Start button (disabled for now)
          FilledButton.icon(
            onPressed: null,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Working'),
          ),
          const SizedBox(height: 8),
          Text(
            'Timer feature coming soon',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface
                  .withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCharacter(
    BuildContext context,
    Character character,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Character',
      message: 'Are you sure you want to delete "${character.name}"?',
      confirmText: 'Delete',
    );

    if (!confirmed) return;

    final repo = context.read<CharacterRepository>();
    await repo.delete(character.id);
    if (!context.mounted) return;
    context.pop();
  }
}

class _CategoryLink extends StatelessWidget {
  final String categoryId;

  const _CategoryLink({required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final catRepo = context.watch<CategoryRepository>();
    final category = catRepo.getById(categoryId);

    return InkWell(
      onTap: () => context.push('/category/$categoryId'),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              Icons.folder,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              category?.name ?? 'Unknown Category',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _StateBadge extends StatelessWidget {
  final CharacterState state;

  const _StateBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      CharacterState.todo => ('TODO', Colors.grey),
      CharacterState.progress => ('IN PROGRESS', Colors.green),
      CharacterState.done => ('DONE', Colors.blue),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
