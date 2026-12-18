import 'package:da_art_list/app/theme.dart';
import 'package:flutter/material.dart';

class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: selected ? AppColors.mint : AppColors.textDim,
          ),
        ),
        selected: selected,
        onSelected: onSelected,
        backgroundColor: Colors.transparent,
        selectedColor: AppColors.mintContainer,
        checkmarkColor: AppColors.mint,
        side: BorderSide(
          color: selected ? AppColors.mint : AppColors.outlineSoft,
          width: 1,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        labelPadding: EdgeInsets.zero,
      ),
    );
  }
}
