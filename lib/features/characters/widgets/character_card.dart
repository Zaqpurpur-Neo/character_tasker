import 'dart:io';

import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/shared/widgets/app_avatar.dart';

import 'package:flutter/material.dart';

class CharacterCard extends StatelessWidget {
  final Character character;
  final String categoryName;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onStart;
  final bool isStartDisabled;

  const CharacterCard({
    super.key,
    required this.character,
    required this.categoryName,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onStart,
    this.isStartDisabled = false,
  });

  Color _getStateColor(CharacterState state) {
    switch (state) {
      case CharacterState.todo:
        return AppColors.textDim;
      case CharacterState.progress:
        return AppColors.mint;
      case CharacterState.done:
        return const Color(0xFF6FBF95);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.outlineSoft, width: 1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: AppAvatar(
                      imagePath: character.imagePath,
                      size: double.infinity,
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getStateColor(character.state),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            character.name,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.text,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 0),
          Text(
            categoryName.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textDim,
              letterSpacing: 0.8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
