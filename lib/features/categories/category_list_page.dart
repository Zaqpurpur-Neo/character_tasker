import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/shared/widgets/app_avatar.dart';
import 'package:da_art_list/shared/widgets/app_panel.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';
import 'package:da_art_list/app/theme.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  String _searchQuery = '';
  String? _selectedTypeId;

  @override
  Widget build(BuildContext context) {
    final catRepo = context.watch<CategoryRepository>();
    final typeRepo = context.watch<CategoryTypeRepository>();
    final charRepo = context.watch<CharacterRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, size: 20),
            tooltip: 'Manage types',
            onPressed: () => context.push('/category-types'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 40,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search_outlined, size: 20),
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
              ),
            ),
          ),
          SizedBox(
            height: 36,
            child: ValueListenableBuilder(
              valueListenable: typeRepo.listenable,
              builder: (context, box, _) {
                final types = typeRepo.getAll();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _TypeChip(
                        label: 'All',
                        selected: _selectedTypeId == null,
                        onTap: () => setState(() => _selectedTypeId = null),
                      ),
                      const SizedBox(width: 8),
                      ...types.map((type) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _TypeChip(
                            label: type.name,
                            selected: _selectedTypeId == type.id,
                            onTap: () => setState(() {
                              _selectedTypeId = _selectedTypeId == type.id
                                  ? null
                                  : type.id;
                            }),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: catRepo.listenable,
              builder: (context, box, _) {
                var categories = catRepo.getAll();

                if (_searchQuery.isNotEmpty) {
                  categories = categories
                      .where(
                        (c) => c.name.toLowerCase().contains(
                          _searchQuery.toLowerCase(),
                        ),
                      )
                      .toList();
                }

                if (_selectedTypeId != null) {
                  categories = categories
                      .where((c) => c.categoryTypeId == _selectedTypeId)
                      .toList();
                }

                if (categories.isEmpty) {
                  return EmptyState(
                    icon: Icons.folder_outlined,
                    title: 'No categories found',
                    subtitle: _searchQuery.isNotEmpty || _selectedTypeId != null
                        ? 'Try adjusting your filters'
                        : 'Create your first category',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final type = typeRepo.getById(category.categoryTypeId);
                    final charCount = charRepo
                        .getByCategory(category.id)
                        .length;

                    return AppPanel(
                      onTap: () => context.push('/category/${category.id}'),
                      child: Row(
                        children: [
                          AppAvatar(
                            imagePath: category.imagePath,
                            size: 44,
                            circle: true,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.name,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.text,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (type != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    type.name.toUpperCase(),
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
                              ],
                            ),
                          ),
                          Text(
                            charCount.toString(),
                            style: const TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textDim,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/category/new'),
        backgroundColor: AppColors.mint,
        foregroundColor: AppColors.background,
        elevation: 0,
        child: const Icon(Icons.add_outlined, size: 20),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.mintContainer : Colors.transparent,
          border: Border.all(
            color: selected ? AppColors.mint : AppColors.outlineSoft,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: selected ? AppColors.mint : AppColors.textDim,
            ),
          ),
        ),
      ),
    );
  }
}
