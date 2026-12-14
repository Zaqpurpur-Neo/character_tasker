import 'package:da_art_list/data/models/category_type.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/shared/widgets/confirm_dialog.dart';
import 'package:da_art_list/shared/widgets/empty_state.dart';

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
              message: 'No category types yet.\nTap + to add one.',
            );
          }

          return ListView.builder(
            itemCount: types.length,
            itemBuilder: (context, index) {
              final type = types[index];
              return ListTile(
                title: Text(type.name),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) =>
                      _handleMenuAction(context, type, value),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'rename', child: Text('Rename')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
                onTap: () => _showRenameDialog(context, type),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    CategoryType type,
    String action,
  ) async {
    if (action == 'rename') {
      await _showRenameDialog(context, type);
    } else if (action == 'delete') {
      await _deleteType(context, type);
    }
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
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final error = await repo.add(controller.text);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              if (error != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(error)));
              }
            },
            child: const Text('Add'),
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
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final error = await repo.rename(type.id, controller.text);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              if (error != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(error)));
              }
            },
            child: const Text('Rename'),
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
