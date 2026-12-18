import 'package:da_art_list/shared/widgets/buttons.dart';
import 'package:da_art_list/app/theme.dart';
import 'package:flutter/material.dart';

Future<bool> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: AppColors.textDim,
        ),
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SecondaryButton(
              onPressed: () => Navigator.of(context).pop(false),
              label: cancelText,
            ),
            const SizedBox(width: 8),
            if (isDestructive)
              DangerButton(
                onPressed: () => Navigator.of(context).pop(true),
                label: confirmText,
              )
            else
              PrimaryButton(
                onPressed: () => Navigator.of(context).pop(true),
                label: confirmText,
              ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}
