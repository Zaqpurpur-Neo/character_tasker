import 'package:da_art_list/data/models/category_type.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/shared/widgets/app_list_row.dart';
import 'package:da_art_list/shared/widgets/buttons.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';
import 'package:da_art_list/app/theme.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CategoryTypePage extends StatelessWidget {
  const CategoryTypePage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<CategoryTypeRepository>();

    return Scaffold(
      appBar: AppBar(title: const Text('Category Types')),
      body: ValueListenableBuilder(
        valueListenable: repo.listenable,
        builder: (context, box, _) {
          final types = repo.getAll();
          if (types.isEmpty) {
            return const EmptyState(
              icon: Icons.category_outlined,
              title: 'No category types',
              subtitle: 'Add your first category type',
            );
          }

          return ListView.builder(
            itemCount: types.length,
            itemBuilder: (context, index) {
              final type = types[index];
              return AppListRow(
                title: type.name,
                trailing: IconButton(
                  icon: const Icon(Icons.more_vert_outlined, size: 20),
                  onPressed: () => _showMenu(context, type),
                ),
                onTap: () => _showRenameDialog(context, type),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        backgroundColor: AppColors.mint,
        foregroundColor: AppColors.background,
        elevation: 0,
        child: const Icon(Icons.add_outlined, size: 20),
      ),
    );
  }

  void _showMenu(BuildContext context, CategoryType type) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined, size: 20),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(context);
                _showRenameDialog(context, type);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outlined,
                size: 20,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () {
                Navigator.pop(context);
                _deleteType(context, type);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final controller = TextEditingController();
    final repo = context.read<CategoryTypeRepository>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Category Type'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Type name'),
        ),
        actions: [
          SecondaryButton(
            onPressed: () => Navigator.of(context).pop(),
            label: 'Cancel',
          ),
          const SizedBox(width: 8),
          PrimaryButton(
            onPressed: () async {
              final error = await repo.add(controller.text);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              if (error != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(error)));
              }
            },
            label: 'Add',
          ),
        ],
      ),
    );
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    CategoryType type,
  ) async {
    final controller = TextEditingController(text: type.name);
    final repo = context.read<CategoryTypeRepository>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Category Type'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'New name'),
        ),
        actions: [
          SecondaryButton(
            onPressed: () => Navigator.of(context).pop(),
            label: 'Cancel',
          ),
          const SizedBox(width: 8),
          PrimaryButton(
            onPressed: () async {
              final error = await repo.rename(type.id, controller.text);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              if (error != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(error)));
              }
            },
            label: 'Rename',
          ),
        ],
      ),
    );
  }

  Future<void> _deleteType(BuildContext context, CategoryType type) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Delete Type',
      message: 'Are you sure you want to delete "${type.name}"?',
      confirmText: 'Delete',
      isDestructive: true,
    );

    if (!confirmed) return;

    final repo = context.read<CategoryTypeRepository>();
    final error = await repo.delete(type.id);
    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }
}
