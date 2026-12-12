// import 'package:flutter/material.dart';

// import '../utils/app_text_styles.dart';
// import '../utils/responsive_extension.dart';

// class BottomActionButton extends StatelessWidget {
//   final String label;
//   final VoidCallback onPressed;
//   final IconData icon;
//   final Color? backgroundColor;

//   const BottomActionButton({
//     super.key,
//     required this.label,
//     required this.onPressed,
//     this.icon = Icons.add,
//     this.backgroundColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (context.isMobile) {
//       return MobileBottomActionButton(
//         label: label,
//         onPressed: onPressed,
//         icon: icon,
//         backgroundColor: backgroundColor,
//       );
//     }

//     return DesktopBottomActionButton(
//       label: label,
//       onPressed: onPressed,
//       icon: icon,
//       backgroundColor: backgroundColor,
//     );
//   }
// }

// class MobileBottomActionButton extends StatelessWidget {
//   final String label;
//   final VoidCallback onPressed;
//   final IconData icon;
//   final Color? backgroundColor;

//   const MobileBottomActionButton({
//     super.key,
//     required this.label,
//     required this.onPressed,
//     required this.icon,
//     this.backgroundColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Center(
//         child: ConstrainedBox(
//           constraints: BoxConstraints(maxWidth: context.desktopWidthSize),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//             child: ElevatedButton.icon(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: backgroundColor ?? context.primaryColor,
//                 foregroundColor: Colors.white,
//                 minimumSize: const Size.fromHeight(52),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               icon: Icon(icon, size: 20),
//               label: Text(
//                 label,
//                 style: AppTextStyles.titleMedium(
//                   context,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               onPressed: onPressed,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class DesktopBottomActionButton extends StatelessWidget {
//   final String label;
//   final VoidCallback onPressed;
//   final IconData icon;
//   final Color? backgroundColor;

//   const DesktopBottomActionButton({
//     super.key,
//     required this.label,
//     required this.onPressed,
//     required this.icon,
//     this.backgroundColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Center(
//         child: ConstrainedBox(
//           constraints: BoxConstraints(maxWidth: context.desktopWidthSize),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//             child: ElevatedButton.icon(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: backgroundColor ?? Colors.indigo.shade600,
//                 foregroundColor: Colors.white,
//                 minimumSize: const Size.fromHeight(48),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               icon: Icon(icon, size: 19),
//               label: Text(
//                 label,
//                 style: AppTextStyles.titleMedium(
//                   context,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               onPressed: onPressed,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }