import 'dart:io';

import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/data/repositories/settings_repository.dart';
import 'package:da_art_list/shared/widgets/app_avatar.dart';
import 'package:da_art_list/shared/widgets/app_panel.dart';
import 'package:da_art_list/shared/widgets/timer_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CurrentWorkCard extends StatelessWidget {
  const CurrentWorkCard({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsRepo = context.read<SettingsRepository>();
    final charRepo = context.read<CharacterRepository>();

    return ValueListenableBuilder(
      valueListenable: settingsRepo.listenable,
      builder: (context, settingsBox, _) {
        final activeId = settingsRepo.activeCharacterId;

        return ValueListenableBuilder(
          valueListenable: charRepo.listenable,
          builder: (context, charBox, _) {
            if (activeId == null) {
              return _buildEmptyState(context);
            }

            final character = charRepo.getById(activeId);
            if (character == null) {
              settingsRepo.setActiveCharacterId(null);
              return _buildEmptyState(context);
            }

            final catRepo = context.read<CategoryRepository>();
            final category = catRepo.getById(character.categoryId);

            return _buildActiveState(context, character, category);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return AppPanel(
      dashed: true,
      padding: 24,
      child: SizedBox(
        height: 120,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.play_circle_outline,
                size: 32,
                color: AppColors.textDim.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 8),
              const Text(
                'Not working on anything',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textDim,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveState(BuildContext context, character, category) {
    return AppPanel(
      selected: true,
      padding: 16,
      onTap: () => context.push('/character/${character.id}'),
      child: Row(
        children: [
          AppAvatar(imagePath: character.imagePath, size: 64),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.mint,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'NOW WORKING',
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.mint,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  character.name,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (category != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    category.name,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textDim,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                TimerText(character: character),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
