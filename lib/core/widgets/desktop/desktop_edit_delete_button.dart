import 'package:flutter/material.dart';

class DesktopEditDeleteButtons extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final double iconSize;
  final double spacing;

  const DesktopEditDeleteButtons({
    super.key,
    required this.onEdit,
    required this.onDelete,
    this.iconSize = 19,
    this.spacing = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.edit_outlined, size: iconSize),
          color: Colors.indigo.shade700,
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints(),
          visualDensity: VisualDensity.compact,
          onPressed: onEdit,
        ),
        SizedBox(width: spacing),
        IconButton(
          icon: Icon(Icons.delete_outline, size: iconSize),
          color: Colors.red.shade600,
          padding: const EdgeInsets.all(4),
          constraints: const BoxConstraints(),
          visualDensity: VisualDensity.compact,
          onPressed: onDelete,
        ),
      ],
    );
  }
}