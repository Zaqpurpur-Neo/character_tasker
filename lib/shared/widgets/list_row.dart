import 'package:da_art_list/app/theme.dart';
import 'package:flutter/material.dart';

class ListRow extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool showDivider;

  const ListRow({
    super.key,
    required this.child,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: child,
          ),
        ),
        if (showDivider) const Divider(color: AppColors.outlineSoft, height: 1),
      ],
    );
  }
}
