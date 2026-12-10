import 'package:flutter/material.dart';

import '../utils/app_text_styles.dart';

class AppDialog {
  static void showDeleteConfirm(
    BuildContext context, {
    required String title,
    required String content,
    required VoidCallback onDelete,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          title,
          style: AppTextStyles.titleMedium(dialogContext),
        ),
        content: Text(
          content,
          style: AppTextStyles.body(dialogContext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              '취소',
              style: AppTextStyles.body(dialogContext),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(dialogContext);
              onDelete(); // 삭제 실행 콜백
            },
            child: Text(
              '삭제',
              style: AppTextStyles.body(
                dialogContext,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}