import 'dart:io';
import 'dart:ui';

import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/data/repositories/settings_repository.dart';
import 'package:da_art_list/shared/utils/format_duration.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/timer_text.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CharacterDetailPage extends StatelessWidget {
  final String characterId;

  const CharacterDetailPage({super.key, required this.characterId});

  @override
  Widget build(BuildContext context) {
    final charRepo = context.read<CharacterRepository>();
    final settingsRepo = context.read<SettingsRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Character Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/character/$characterId/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteCharacter(context, characterId),
          ),
        ],
      ),
      // ValueListenableBuilder ensures the UI instantly reacts to state changes
      body: ValueListenableBuilder(
        valueListenable: charRepo.listenable,
        builder: (context, box, _) {
          final character = charRepo.getById(characterId);
          if (character == null) {
            return const Center(child: Text('Character not found'));
          }

          final activeId = settingsRepo.activeCharacterId;
          final isActive = character.id == activeId;
          final anotherIsActive = activeId != null && !isActive;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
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
              Text(
                character.name,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _CategoryLink(categoryId: character.categoryId),
              const SizedBox(height: 16),
              _StateBadge(state: character.state),
              const SizedBox(height: 32),

              // --- STATE-BASED UI ---
              if (character.state == CharacterState.progress) ...[
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Time Elapsed',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TimerText(character: character),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _cancelCharacter(context, character),
                              icon: const Icon(Icons.stop),
                              label: const Text('Cancel'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                foregroundColor: Theme.of(context)
                                    .colorScheme
                                    .error,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () =>
                                  _finishCharacter(context, character),
                              icon: const Icon(Icons.check),
                              label: const Text('Done'),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else if (character.state == CharacterState.done) ...[
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Total Time',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        formatDuration(
                          Duration(seconds: character.totalWorkedSeconds),
                        ),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                      if (character.completedAt != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Completed on ${character.completedAt!.day}/${character.completedAt!.month}/${character.completedAt!.year}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                              ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () => _undoCharacter(context, character),
                        icon: const Icon(Icons.undo),
                        label: const Text('Undo to Todo'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Center(
                  child: Column(
                    children: [
                      if (anotherIsActive) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 20,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Finish or cancel the current character first',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      FilledButton.icon(
                        onPressed: anotherIsActive
                            ? null
                            : () => _startCharacter(context, character),
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start Working'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (character.description.isNotEmpty) ...[
                const SizedBox(height: 32),
                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  character.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // ... (Keep the exact same _startCharacter, _cancelCharacter, _finishCharacter, _undoCharacter, and _deleteCharacter methods from the previous version here) ...
  // I am omitting them for brevity, but keep them exactly as they were in your file.

  Future<void> _startCharacter(
    BuildContext context,
    Character character,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Start Working',
      message: 'Start working on ${character.name}?',
      confirmText: 'Start',
    );
    if (!confirmed || !context.mounted) return;
    final error = await context.read<CharacterRepository>().startCharacter(
      character.id,
    );
    if (context.mounted && error != null)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _cancelCharacter(
    BuildContext context,
    Character character,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Cancel Work',
      message: 'Cancel working on ${character.name}? Time spent will be saved.',
      confirmText: 'Cancel',
    );
    if (!confirmed || !context.mounted) return;
    final error = await context.read<CharacterRepository>().cancelCharacter(
      character.id,
    );
    if (context.mounted && error != null)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _finishCharacter(
    BuildContext context,
    Character character,
  ) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Finish Work',
      message: 'Mark ${character.name} as done?',
      confirmText: 'Done',
    );
    if (!confirmed || !context.mounted) return;
    final error = await context.read<CharacterRepository>().finishCharacter(
      character.id,
    );
    if (context.mounted && error != null)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _undoCharacter(BuildContext context, Character character) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Undo',
      message: 'Mark ${character.name} as todo again?',
      confirmText: 'Undo',
    );
    if (!confirmed || !context.mounted) return;
    final error = await context.read<CharacterRepository>().undoCharacter(
      character.id,
    );
    if (context.mounted && error != null)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _deleteCharacter(BuildContext context, String id) async {
    final charRepo = context.read<CharacterRepository>();
    final character = charRepo.getById(id);
    if (character == null) return;

    final isProgress = character.state == CharacterState.progress;
    final message = isProgress
        ? 'WARNING: This character is currently in progress. Deleting it will stop the timer and remove all data. Are you sure?'
        : 'Are you sure you want to delete "${character.name}"?';

    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Character',
      message: message,
      confirmText: 'Delete',
    );
    if (!confirmed || !context.mounted) return;

    await charRepo.delete(id);
    if (context.mounted) context.pop();
  }
}

// ... (Keep _CategoryLink and _StateBadge widgets exactly as they were) ...
class _CategoryLink extends StatelessWidget {
  final String categoryId;
  const _CategoryLink({required this.categoryId});
  @override
  Widget build(BuildContext context) {
    final catRepo = context.read<CategoryRepository>();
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
