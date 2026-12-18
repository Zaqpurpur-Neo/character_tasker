import 'dart:io';
import 'dart:ui';

import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/data/repositories/settings_repository.dart';
import 'package:da_art_list/shared/utils/format_duration.dart';
import 'package:da_art_list/shared/widgets/app_panel.dart';
import 'package:da_art_list/shared/widgets/buttons.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/section_label.dart';
import 'package:da_art_list/shared/widgets/status_badge.dart';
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
        title: const Text('Character'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () => context.push('/character/$characterId/edit'),
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outlined,
              size: 20,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _deleteCharacter(context, characterId),
          ),
        ],
      ),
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
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              80,
            ), // Added bottom padding
            children: [
              // Image
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.outlineSoft, width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: AspectRatio(
                    aspectRatio: 4 / 5,
                    child: Image.file(
                      File(character.imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.image_outlined,
                          size: 48,
                          color: AppColors.textDim,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Name
              Text(
                character.name,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),

              // Category
              _CategoryLink(categoryId: character.categoryId),
              const SizedBox(height: 12),

              // Status badge
              StatusBadge(state: character.state),
              const SizedBox(height: 24),

              // Metadata panel
              AppPanel(
                padding: 0,
                child: Column(
                  children: [
                    _MetadataRow(
                      label: 'CREATED',
                      value:
                          '${character.createdAt.day}/${character.createdAt.month}/${character.createdAt.year}',
                    ),
                    if (character.state == CharacterState.progress &&
                        character.startedAt != null)
                      _MetadataRow(
                        label: 'STARTED',
                        value:
                            '${character.startedAt!.day}/${character.startedAt!.month}/${character.startedAt!.year}',
                      ),
                    if (character.completedAt != null)
                      _MetadataRow(
                        label: 'COMPLETED',
                        value:
                            '${character.completedAt!.day}/${character.completedAt!.month}/${character.completedAt!.year}',
                      ),
                    _MetadataRow(
                      label: 'TIME WORKED',
                      value: formatDuration(
                        Duration(seconds: character.totalWorkedSeconds),
                      ),
                      showDivider: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Description
              if (character.description.isNotEmpty) ...[
                const SectionLabel(text: 'NOTES'),
                AppPanel(
                  child: Text(
                    character.description,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.text,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Action buttons
              if (character.state == CharacterState.progress) ...[
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        onPressed: () => _cancelCharacter(context, character),
                        label: 'Cancel',
                        icon: Icons.stop_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PrimaryButton(
                        onPressed: () => _finishCharacter(context, character),
                        label: 'Done',
                        icon: Icons.check_outlined,
                      ),
                    ),
                  ],
                ),
              ] else if (character.state == CharacterState.done) ...[
                SecondaryButton(
                  onPressed: () => _undoCharacter(context, character),
                  label: 'Undo',
                  icon: Icons.undo_outlined,
                ),
              ] else ...[
                if (anotherIsActive) ...[
                  const Text(
                    'Finish or cancel the current character first',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textDim,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                PrimaryButton(
                  onPressed: anotherIsActive
                      ? null
                      : () => _startCharacter(context, character),
                  label: 'Start',
                  icon: Icons.play_arrow_outlined,
                ),
              ],
            ],
          );
        },
      ),
    );
  }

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
    if (context.mounted && error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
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
    if (context.mounted && error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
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
    if (context.mounted && error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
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
    if (context.mounted && error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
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
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    await charRepo.delete(id);
    if (context.mounted) context.pop();
  }
}

class _CategoryLink extends StatelessWidget {
  final String categoryId;

  const _CategoryLink({required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final catRepo = context.read<CategoryRepository>();
    final category = catRepo.getById(categoryId);

    return InkWell(
      onTap: () => context.push('/category/$categoryId'),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.folder_outlined, size: 16, color: AppColors.mint),
            const SizedBox(width: 4),
            Text(
              category?.name ?? 'Unknown',
              style: const TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.mint,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _MetadataRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDim,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'JetBrainsMono',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(color: AppColors.outlineSoft, height: 1),
      ],
    );
  }
}
