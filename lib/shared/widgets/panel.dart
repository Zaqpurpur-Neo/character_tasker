import 'package:da_art_list/app/theme.dart';
import 'package:flutter/material.dart';

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool filled;

  const Panel({
    super.key,
    required this.child,
    this.padding,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: filled ? AppColors.surface : Colors.transparent,
        border: Border.all(color: AppColors.outlineSoft, width: 1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: child,
    );
  }
}
