import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/shared/widgets/image_picker_field.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CharacterFormPage extends StatefulWidget {
  final String? characterId;

  const CharacterFormPage({super.key, this.characterId});

  @override
  State<CharacterFormPage> createState() => _CharacterFormPageState();
}

class _CharacterFormPageState extends State<CharacterFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedCategoryId;
  String? _imagePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCharacter();
  }

  void _loadCharacter() {
    if (widget.characterId != null) {
      final repo = context.read<CharacterRepository>();
      final character = repo.getById(widget.characterId!);
      if (character != null) {
        _nameController.text = character.name;
        _descriptionController.text = character.description;
        _selectedCategoryId = character.categoryId;
        _imagePath = character.imagePath;
      }
    } else {
      // For new characters, select the first available category
      final catRepo = context.read<CategoryRepository>();
      final categories = catRepo.getAll();
      if (categories.isNotEmpty) {
        _selectedCategoryId = categories.first.id;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category.')),
      );
      return;
    }
    if (_imagePath == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select an image.')));
      return;
    }

    setState(() => _isLoading = true);

    final repo = context.read<CharacterRepository>();
    String? error;

    if (widget.characterId != null) {
      error = await repo.update(
        id: widget.characterId!,
        name: _nameController.text,
        imagePath: _imagePath!,
        description: _descriptionController.text,
      );
    } else {
      error = await repo.add(
        name: _nameController.text,
        categoryId: _selectedCategoryId!,
        imagePath: _imagePath!,
        description: _descriptionController.text,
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
    final catRepo = context.watch<CategoryRepository>();
    final categories = catRepo.getAll();
    final isEditing = widget.characterId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Character' : 'New Character'),
      ),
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

            // Category dropdown
            DropdownButtonFormField<String>(
              initialValue: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: categories.map((category) {
                return DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedCategoryId = value);
              },
            ),
            const SizedBox(height: 24),

            // Image picker (required)
            ImagePickerField(
              imagePath: _imagePath,
              label: 'Image (required)',
              icon: Icons.image,
              onImageChanged: (path) {
                setState(() => _imagePath = path);
              },
            ),
            const SizedBox(height: 24),

            // Description field
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 5,
              minLines: 3,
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
                  : Text(isEditing ? 'Save Changes' : 'Create Character'),
            ),
          ],
        ),
      ),
    );
  }
}
