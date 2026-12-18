import 'package:da_art_list/app/theme.dart';
import 'package:da_art_list/data/models/character.dart';
import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final CharacterState state;

  const StatusBadge({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;
    Color backgroundColor;
    Color borderColor;

    switch (state) {
      case CharacterState.todo:
        label = 'TODO';
        color = AppColors.textDim;
        backgroundColor = Colors.transparent;
        borderColor = AppColors.outline;
        break;
      case CharacterState.progress:
        label = 'IN PROGRESS';
        color = AppColors.mint;
        backgroundColor = AppColors.mintContainer;
        borderColor = AppColors.mint;
        break;
      case CharacterState.done:
        label = 'DONE';
        color = const Color(0xFF6FBF95);
        backgroundColor = Colors.transparent;
        borderColor = AppColors.green;
        break;
    }

    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
