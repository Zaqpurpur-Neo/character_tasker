import 'dart:io';

import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/data/services/image_services.dart';
import 'package:da_art_list/shared/widgets/app_panel.dart';
import 'package:da_art_list/shared/widgets/buttons.dart';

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

  Future<void> _pickImage() async {
    final newPath = await ImageService.pickAndSaveImage();
    if (newPath != null && mounted) {
      setState(() => _imagePath = newPath);
    }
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          children: [
            const Text(
              'NAME',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textDim,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'CATEGORY',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textDim,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.outlineSoft, width: 1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategoryId,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  items: categories.map((category) {
                    return DropdownMenuItem(
                      value: category.id,
                      child: Text(
                        category.name,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: AppColors.text,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedCategoryId = value);
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'IMAGE',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textDim,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            AppPanel(
              dashed: _imagePath == null,
              onTap: _pickImage,
              child: _imagePath != null
                  ? AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.file(File(_imagePath!), fit: BoxFit.cover),
                      ),
                    )
                  : const SizedBox(
                      height: 120,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 32,
                              color: AppColors.textDim,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'TAP TO ADD IMAGE',
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textDim,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            const Text(
              'DESCRIPTION',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textDim,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 5,
              minLines: 3,
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              onPressed: _isLoading ? null : _save,
              label: isEditing ? 'Save' : 'Create',
            ),
          ],
        ),
      ),
    );
  }
}
