import 'dart:io';

import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/data/services/image_services.dart';
import 'package:da_art_list/shared/widgets/app_panel.dart';
import 'package:da_art_list/shared/widgets/buttons.dart';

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

  Future<void> _pickIcon() async {
    final newPath = await ImageService.pickAndSaveImage();
    if (newPath != null && mounted) {
      setState(() => _iconPath = newPath);
    }
  }

  Future<void> _pickBanner() async {
    final newPath = await ImageService.pickAndSaveImage();
    if (newPath != null && mounted) {
      setState(() => _bannerPath = newPath);
    }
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
              'TYPE',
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
                  value: _selectedTypeId,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  items: types.map((type) {
                    return DropdownMenuItem(
                      value: type.id,
                      child: Text(
                        type.name,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: AppColors.text,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedTypeId = value);
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'ICON',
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
              dashed: _iconPath == null,
              onTap: _pickIcon,
              child: _iconPath != null
                  ? AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.file(File(_iconPath!), fit: BoxFit.cover),
                      ),
                    )
                  : const SizedBox(
                      height: 80,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 24,
                              color: AppColors.textDim,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'TAP TO ADD',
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
              'BANNER',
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
              dashed: _bannerPath == null,
              onTap: _pickBanner,
              child: _bannerPath != null
                  ? AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.file(
                          File(_bannerPath!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  : const SizedBox(
                      height: 100,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.panorama_outlined,
                              size: 24,
                              color: AppColors.textDim,
                            ),
                            SizedBox(height: 4),
                            Text(
                              'TAP TO ADD',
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
