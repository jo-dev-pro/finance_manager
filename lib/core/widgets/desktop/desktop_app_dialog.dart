import 'package:flutter/material.dart';

import '../../utils/app_text_styles.dart';

class DesktopAppDialog extends StatelessWidget { 
  final String title;
  final String content;
  final VoidCallback onDelete;

  const DesktopAppDialog({
    super.key,
    required this.title,
    required this.content,
    required this.onDelete,
  });

  static void showDeleteConfirm(
    BuildContext context, {
    required String title,
    required String content,
    required VoidCallback onDelete,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => DesktopAppDialog(
        title: title,
        content: content,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 20, 16),
      title: Text(
        title,
        style: AppTextStyles.titleMedium(
          context,
          color: Colors.indigo.shade900,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Text(
          content,
          style: AppTextStyles.body(context),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            '취소',
            style: AppTextStyles.body(context),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () {
            Navigator.pop(context);
            onDelete();
          },
          child: Text(
            '삭제',
            style: AppTextStyles.body(
              context,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}