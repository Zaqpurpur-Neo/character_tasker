import 'dart:io';

import 'package:da_art_list/app/theme.dart';
import 'package:flutter/material.dart';

class AppAvatar extends StatelessWidget {
  final String? imagePath;
  final double size;
  final bool circle;

  const AppAvatar({
    super.key,
    this.imagePath,
    this.size = 40,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = circle ? null : BorderRadius.circular(6);
    final shape = circle ? BoxShape.circle : BoxShape.rectangle;

    Widget content;
    if (imagePath != null && imagePath!.isNotEmpty) {
      final file = File(imagePath!);
      if (file.existsSync()) {
        content = circle
            ? ClipOval(
                // <-- Use ClipOval for circle
                child: Image.file(
                  file,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildPlaceholder(),
                ),
              )
            : ClipRRect(
                // <-- Keep ClipRRect for rounded corners
                borderRadius: borderRadius ?? BorderRadius.zero,
                child: Image.file(
                  file,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildPlaceholder(),
                ),
              );
      } else {
        content = _buildPlaceholder();
      }
    } else {
      content = _buildPlaceholder();
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: borderRadius,
        border: Border.all(color: AppColors.outlineSoft, width: 1),
      ),
      child: content,
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: circle ? null : BorderRadius.circular(6),
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: Icon(
        Icons.image_outlined,
        size: size * 0.5,
        color: AppColors.textDim,
      ),
    );
  }
}
