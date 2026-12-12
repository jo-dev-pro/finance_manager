// import 'package:flutter/material.dart';

// import '../utils/app_text_styles.dart';
// import '../utils/responsive_extension.dart';

// class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
//   const MainAppBar({
//     super.key,
//     required this.titleText,
//     this.actions,
//     this.showBackButton,
//     this.onBackPressed,
//     this.bottom,
//     this.elevation = 0,
//     this.scrolledUnderElevation = 0,
//   });

//   final String titleText;
//   final List<Widget>? actions;
//   final bool? showBackButton;
//   final VoidCallback? onBackPressed;
//   final PreferredSizeWidget? bottom;
//   final double elevation;
//   final double scrolledUnderElevation;

//   @override
//   Widget build(BuildContext context) {
//     final bool canPop = showBackButton ?? Navigator.canPop(context);

//     if (context.isMobile) {
//       return MobileMainAppBar(
//         titleText: titleText,
//         canPop: canPop,
//         actions: actions,
//         onBackPressed: onBackPressed,
//         bottom: bottom,
//         elevation: elevation,
//         scrolledUnderElevation: scrolledUnderElevation,
//       );
//     }

//     return DesktopMainAppBar(
//       titleText: titleText,
//       canPop: canPop,
//       actions: actions,
//       onBackPressed: onBackPressed,
//       bottom: bottom,
//       elevation: elevation,
//       scrolledUnderElevation: scrolledUnderElevation,
//     );
//   }

//   @override
//   Size get preferredSize =>
//       Size.fromHeight(48.0 + (bottom?.preferredSize.height ?? 0.0));
// }

// class MobileMainAppBar extends StatelessWidget implements PreferredSizeWidget {
//   const MobileMainAppBar({
//     super.key,
//     required this.titleText,
//     required this.canPop,
//     this.actions,
//     this.onBackPressed,
//     this.bottom,
//     this.elevation = 0,
//     this.scrolledUnderElevation = 0,
//   });

//   final String titleText;
//   final bool canPop;
//   final List<Widget>? actions;
//   final VoidCallback? onBackPressed;
//   final PreferredSizeWidget? bottom;
//   final double elevation;
//   final double scrolledUnderElevation;

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       backgroundColor: context.backgroundColor,
//       automaticallyImplyLeading: false,
//       titleSpacing: 0,
//       toolbarHeight: 48,
//       elevation: elevation,
//       scrolledUnderElevation: scrolledUnderElevation,
//       title: Center(
//         child: ConstrainedBox(
//           constraints: BoxConstraints(maxWidth: context.desktopWidthSize),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             child: Row(
//               children: [
//                 if (canPop) ...[
//                   IconButton(
//                     icon: const Icon(Icons.arrow_back),
//                     padding: EdgeInsets.zero,
//                     constraints: const BoxConstraints(),
//                     visualDensity: VisualDensity.compact,
//                     onPressed:
//                         onBackPressed ?? () => Navigator.of(context).maybePop(),
//                   ),
//                   const SizedBox(width: 10),
//                 ],
//                 Expanded(
//                   child: Text(
//                     titleText,
//                     style: AppTextStyles.titleMedium(
//                       context,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (actions != null) ...actions!,
//               ],
//             ),
//           ),
//         ),
//       ),
//       bottom: bottom,
//     );
//   }

//   @override
//   Size get preferredSize =>
//       Size.fromHeight(48.0 + (bottom?.preferredSize.height ?? 0.0));
// }

// class DesktopMainAppBar extends StatelessWidget implements PreferredSizeWidget {
//   const DesktopMainAppBar({
//     super.key,
//     required this.titleText,
//     required this.canPop,
//     this.actions,
//     this.onBackPressed,
//     this.bottom,
//     this.elevation = 0,
//     this.scrolledUnderElevation = 0,
//   });

//   final String titleText;
//   final bool canPop;
//   final List<Widget>? actions;
//   final VoidCallback? onBackPressed;
//   final PreferredSizeWidget? bottom;
//   final double elevation;
//   final double scrolledUnderElevation;

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       backgroundColor: context.backgroundColor,
//       automaticallyImplyLeading: false,
//       titleSpacing: 0,
//       toolbarHeight: 48,
//       elevation: elevation,
//       scrolledUnderElevation: scrolledUnderElevation,
//       title: Center(
//         child: ConstrainedBox(
//           constraints: BoxConstraints(maxWidth: context.desktopWidthSize),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16),
//             child: Row(
//               children: [
//                 if (canPop) ...[
//                   IconButton(
//                     icon: const Icon(Icons.arrow_back),
//                     padding: EdgeInsets.zero,
//                     constraints: const BoxConstraints(),
//                     visualDensity: VisualDensity.compact,
//                     onPressed:
//                         onBackPressed ?? () => Navigator.of(context).maybePop(),
//                   ),
//                   const SizedBox(width: 12),
//                 ],
//                 Expanded(
//                   child: Text(
//                     titleText,
//                     style: AppTextStyles.titleMedium(
//                       context,
//                       color: Colors.indigo.shade900,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (actions != null) ...actions!,
//               ],
//             ),
//           ),
//         ),
//       ),
//       bottom: bottom,
//     );
//   }

//   @override
//   Size get preferredSize =>
//       Size.fromHeight(48.0 + (bottom?.preferredSize.height ?? 0.0));
// }