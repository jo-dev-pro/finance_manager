// import 'package:flutter/material.dart';

// import '../utils/responsive_extension.dart';

// class EditDeleteButtons extends StatelessWidget {
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;
//   final double? iconSize;
//   final double? spacing;

//   const EditDeleteButtons({
//     super.key,
//     required this.onEdit,
//     required this.onDelete,
//     this.iconSize,
//     this.spacing,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (context.isMobile) {
//       return MobileEditDeleteButtons(
//         onEdit: onEdit,
//         onDelete: onDelete,
//         iconSize: iconSize ?? 18,
//         spacing: spacing ?? 4,
//       );
//     }

//     return DesktopEditDeleteButtons(
//       onEdit: onEdit,
//       onDelete: onDelete,
//       iconSize: iconSize ?? 19,
//       spacing: spacing ?? 6,
//     );
//   }
// }

// class MobileEditDeleteButtons extends StatelessWidget {
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;
//   final double iconSize;
//   final double spacing;

//   const MobileEditDeleteButtons({
//     super.key,
//     required this.onEdit,
//     required this.onDelete,
//     required this.iconSize,
//     required this.spacing,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         IconButton(
//           icon: Icon(Icons.edit, size: iconSize),
//           color: Colors.grey.shade700,
//           padding: EdgeInsets.zero,
//           constraints: const BoxConstraints(),
//           visualDensity: VisualDensity.compact,
//           onPressed: onEdit,
//         ),
//         SizedBox(width: spacing),
//         IconButton(
//           icon: Icon(Icons.delete_outline, size: iconSize),
//           color: Colors.red.shade400,
//           padding: EdgeInsets.zero,
//           constraints: const BoxConstraints(),
//           visualDensity: VisualDensity.compact,
//           onPressed: onDelete,
//         ),
//       ],
//     );
//   }
// }

// class DesktopEditDeleteButtons extends StatelessWidget {
//   final VoidCallback onEdit;
//   final VoidCallback onDelete;
//   final double iconSize;
//   final double spacing;

//   const DesktopEditDeleteButtons({
//     super.key,
//     required this.onEdit,
//     required this.onDelete,
//     required this.iconSize,
//     required this.spacing,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         IconButton(
//           icon: Icon(Icons.edit_outlined, size: iconSize),
//           color: Colors.indigo.shade700,
//           padding: const EdgeInsets.all(4),
//           constraints: const BoxConstraints(),
//           visualDensity: VisualDensity.compact,
//           onPressed: onEdit,
//         ),
//         SizedBox(width: spacing),
//         IconButton(
//           icon: Icon(Icons.delete_outline, size: iconSize),
//           color: Colors.red.shade600,
//           padding: const EdgeInsets.all(4),
//           constraints: const BoxConstraints(),
//           visualDensity: VisualDensity.compact,
//           onPressed: onDelete,
//         ),
//       ],
//     );
//   }
// }