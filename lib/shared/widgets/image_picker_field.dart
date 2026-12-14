import 'dart:io';

import 'package:da_art_list/data/services/image_services.dart';
import 'package:flutter/material.dart';

/// A field that shows an image preview and allows picking a new image or removing it.
class ImagePickerField extends StatelessWidget {
  final String? imagePath;
  final String label;
  final IconData icon;
  final ValueChanged<String?> onImageChanged;

  const ImagePickerField({
    super.key,
    required this.imagePath,
    required this.label,
    required this.icon,
    required this.onImageChanged,
  });

  Future<void> _pickImage(BuildContext context) async {
    final newPath = await ImageService.pickAndSaveImage();
    if (newPath != null) {
      onImageChanged(newPath);
    }
  }

  void _removeImage(BuildContext context) {
    onImageChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 120,
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: imagePath != null
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(imagePath!),
                        width: double.infinity,
                        height: 120,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.5),
                        ),
                        onPressed: () => _removeImage(context),
                      ),
                    ),
                  ],
                )
              : InkWell(
                  onTap: () => _pickImage(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          icon,
                          size: 40,
                          color: Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap to pick',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
