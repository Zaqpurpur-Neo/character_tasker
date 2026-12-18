import 'dart:io';

import 'package:da_art_list/data/models/category.dart';
import 'package:da_art_list/data/models/character.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/features/characters/character_view_mode.dart';
import 'package:da_art_list/features/characters/widgets/character_card.dart';
import 'package:da_art_list/shared/widgets/app_avatar.dart';
import 'package:da_art_list/shared/widgets/app_list_row.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';
import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/shared/widgets/section_label.dart';
import 'package:da_art_list/shared/widgets/status_badge.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CategoryDetailPage extends StatelessWidget {
  final String categoryId;

  const CategoryDetailPage({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final catRepo = context.watch<CategoryRepository>();
    final typeRepo = context.watch<CategoryTypeRepository>();
    final charRepo = context.watch<CharacterRepository>();
    final viewMode = context.watch<CharacterViewModeNotifier>();
    final category = catRepo.getById(categoryId);

    if (category == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Category not found')),
      );
    }

    final type = typeRepo.getById(category.categoryTypeId);
    final characters = charRepo.getByCategory(categoryId);

    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: [
          IconButton(
            icon: Icon(
              viewMode.value == CharacterViewMode.list
                  ? Icons.grid_view_outlined
                  : Icons.list_outlined,
              size: 20,
            ),
            onPressed: () => viewMode.toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () => context.push('/category/$categoryId/edit'),
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outlined,
              size: 20,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => _deleteCategory(context, category),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Banner
          SizedBox(
            height: 180, // Increased from 140
            child: Stack(
              clipBehavior: Clip.none, // Allow avatar to overflow
              alignment: Alignment.bottomCenter,
              children: [
                if (category.bannerImagePath != null)
                  Container(
                    width: double.infinity,
                    height: 180,
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.outlineSoft,
                          width: 1,
                        ),
                      ),
                    ),
                    child: ClipRect(
                      child: Image.file(
                        File(category.bannerImagePath!),
                        fit: BoxFit.cover,
                        height: 180,
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    height: 180,
                    color: AppColors.surface,
                    child: CustomPaint(
                      painter: _DotGridPainter(),
                      child: const SizedBox.expand(),
                    ),
                  ),
                Positioned(
                  bottom: -36,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.background,
                    ),
                    padding: const EdgeInsets.all(3),
                    child: AppAvatar(
                      imagePath: category.imagePath,
                      size: 72,
                      circle: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 56),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                if (type != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    type.name.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDim,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.outlineSoft, height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SectionLabel(text: 'CHARACTERS'),
          ),
          if (characters.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: EmptyState(
                icon: Icons.people_outlined,
                title: 'No characters yet',
                subtitle: 'Add characters to this category',
              ),
            )
          else if (viewMode.value == CharacterViewMode.grid)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.65,
                ),
                itemCount: characters.length,
                itemBuilder: (context, index) {
                  final character = characters[index];
                  return CharacterCard(
                    character: character,
                    categoryName: category.name,
                    onTap: () => context.push('/character/${character.id}'),
                  );
                },
              ),
            )
          else
            ...characters.map((character) {
              return AppListRow(
                leading: AppAvatar(imagePath: character.imagePath, size: 48),
                title: character.name,
                subtitle: category.name.toUpperCase(),
                trailing: StatusBadge(state: character.state),
                onTap: () => context.push('/character/${character.id}'),
              );
            }),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _deleteCategory(BuildContext context, category) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Category',
      message: 'Are you sure you want to delete "${category.name}"?',
      confirmText: 'Delete',
      isDestructive: true,
    );

    if (!confirmed || !context.mounted) return;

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

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.outlineSoft
      ..strokeWidth = 1.5
      ..style = PaintingStyle.fill;

    const spacing = 16.0;
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 0.75, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
