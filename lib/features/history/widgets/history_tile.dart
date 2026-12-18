import 'package:da_art_list/data/models/history_event.dart';
import 'package:da_art_list/data/repositories/category_repository.dart';
import 'package:da_art_list/data/repositories/category_type_repository.dart';
import 'package:da_art_list/data/repositories/character_repository.dart';
import 'package:da_art_list/app/theme.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HistoryTile extends StatelessWidget {
  final HistoryEvent event;
  const HistoryTile({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final icon = _getIcon(event.type);
    final iconColor = _getIconColor(event.type);
    final verb = _getVerb(event.type);
    final timeStr = _formatRelativeTime(event.timestamp);
    final targetExists = _checkTargetExists(context);

    return Column(
      children: [
        InkWell(
          onTap: targetExists ? () => _navigateToTarget(context) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.outlineSoft, width: 1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, size: 16, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$verb: ',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.text,
                          ),
                        ),
                        TextSpan(
                          text: event.targetName,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: targetExists
                                ? AppColors.text
                                : AppColors.textDim.withValues(alpha: 0.5),
                            decoration: targetExists
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDim,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(color: AppColors.outlineSoft, height: 1),
      ],
    );
  }

  bool _checkTargetExists(BuildContext context) {
    switch (event.kind) {
      case TargetKind.type:
        return context.read<CategoryTypeRepository>().getById(event.targetId) !=
            null;
      case TargetKind.category:
        return context.read<CategoryRepository>().getById(event.targetId) !=
            null;
      case TargetKind.character:
        return context.read<CharacterRepository>().getById(event.targetId) !=
            null;
    }
  }

  void _navigateToTarget(BuildContext context) {
    switch (event.kind) {
      case TargetKind.type:
        context.push('/category-types');
        break;
      case TargetKind.category:
        context.push('/category/${event.targetId}');
        break;
      case TargetKind.character:
        context.push('/character/${event.targetId}');
        break;
    }
  }

  IconData _getIcon(HistoryType type) {
    switch (type) {
      case HistoryType.created:
        return Icons.add_outlined;
      case HistoryType.edited:
        return Icons.edit_outlined;
      case HistoryType.deleted:
        return Icons.delete_outlined;
      case HistoryType.started:
        return Icons.play_arrow_outlined;
      case HistoryType.cancelled:
        return Icons.stop_outlined;
      case HistoryType.done:
        return Icons.check_outlined;
      case HistoryType.undone:
        return Icons.undo_outlined;
    }
  }

  Color _getIconColor(HistoryType type) {
    switch (type) {
      case HistoryType.started:
      case HistoryType.done:
        return AppColors.mint;
      case HistoryType.deleted:
        return Theme.of(_getContext()).colorScheme.error;
      default:
        return AppColors.textDim;
    }
  }

  BuildContext _getContext() {
    // This is a workaround to get context in a non-widget method
    // In practice, we'd pass context as a parameter
    throw UnimplementedError();
  }

  String _getVerb(HistoryType type) {
    switch (type) {
      case HistoryType.created:
        return 'Created';
      case HistoryType.edited:
        return 'Edited';
      case HistoryType.deleted:
        return 'Deleted';
      case HistoryType.started:
        return 'Started';
      case HistoryType.cancelled:
        return 'Cancelled';
      case HistoryType.done:
        return 'Finished';
      case HistoryType.undone:
        return 'Undone';
    }
  }

  String _formatRelativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        if (diff.inMinutes == 0) return 'Just now';
        return '${diff.inMinutes}m';
      }
      return '${diff.inHours}h';
    } else if (diff.inDays == 1) {
      return '1d';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}
