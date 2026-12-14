import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/shared/widgets/image_picker_field.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CategoryFormPage extends StatefulWidget {
  final String? categoryId;

  const CategoryFormPage({super.key, this.categoryId});

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedTypeId;
  String? _iconPath;
  String? _bannerPath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategory();
  }

  void _loadCategory() {
    if (widget.categoryId != null) {
      final repo = context.read<CategoryRepository>();
      final category = repo.getById(widget.categoryId!);
      if (category != null) {
        _nameController.text = category.name;
        _selectedTypeId = category.categoryTypeId;
        _iconPath = category.imagePath;
        _bannerPath = category.bannerImagePath;
      }
    } else {
      // For new categories, select the first available type
      final typeRepo = context.read<CategoryTypeRepository>();
      final types = typeRepo.getAll();
      if (types.isNotEmpty) {
        _selectedTypeId = types.first.id;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTypeId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a type.')));
      return;
    }

    setState(() => _isLoading = true);

    final repo = context.read<CategoryRepository>();
    String? error;

    if (widget.categoryId != null) {
      error = await repo.update(
        id: widget.categoryId!,
        name: _nameController.text,
        imagePath: _iconPath,
        bannerImagePath: _bannerPath,
      );
    } else {
      error = await repo.add(
        name: _nameController.text,
        categoryTypeId: _selectedTypeId!,
        imagePath: _iconPath,
        bannerImagePath: _bannerPath,
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeRepo = context.watch<CategoryTypeRepository>();
    final types = typeRepo.getAll();
    final isEditing = widget.categoryId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Category' : 'New Category')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Type dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedTypeId,
              decoration: const InputDecoration(
                labelText: 'Type',
                border: OutlineInputBorder(),
              ),
              items: types.map((type) {
                return DropdownMenuItem(value: type.id, child: Text(type.name));
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedTypeId = value);
              },
            ),
            const SizedBox(height: 24),

            // Icon image picker
            ImagePickerField(
              imagePath: _iconPath,
              label: 'Icon (optional)',
              icon: Icons.image,
              onImageChanged: (path) {
                setState(() => _iconPath = path);
              },
            ),
            const SizedBox(height: 24),

            // Banner image picker
            ImagePickerField(
              imagePath: _bannerPath,
              label: 'Banner (optional)',
              icon: Icons.panorama,
              onImageChanged: (path) {
                setState(() => _bannerPath = path);
              },
            ),
            const SizedBox(height: 32),

            // Save button
            FilledButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Save Changes' : 'Create Category'),
            ),
          ],
        ),
      ),
    );
  }
}
