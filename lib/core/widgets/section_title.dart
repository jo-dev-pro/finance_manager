// import 'package:flutter/material.dart';

// import '../utils/app_text_styles.dart';
// import '../utils/responsive_extension.dart';

// class SectionTitle extends StatelessWidget {
//   final String title;
//   final double? topSpacing;
//   final double? bottomSpacing;
//   final Color? color;

//   const SectionTitle(
//     this.title, {
//     super.key,
//     this.topSpacing,
//     this.bottomSpacing,
//     this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (context.isMobile) {
//       return MobileSectionTitle(
//         title,
//         topSpacing: topSpacing ?? 12.0,
//         bottomSpacing: bottomSpacing ?? 12.0,
//         color: color,
//       );
//     }

//     return DesktopSectionTitle(
//       title,
//       topSpacing: topSpacing ?? 14.0,
//       bottomSpacing: bottomSpacing ?? 12.0,
//       color: color,
//     );
//   }
// }

// class MobileSectionTitle extends StatelessWidget {
//   final String title;
//   final double topSpacing;
//   final double bottomSpacing;
//   final Color? color;

//   const MobileSectionTitle(
//     this.title, {
//     super.key,
//     required this.topSpacing,
//     required this.bottomSpacing,
//     this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(
//         top: topSpacing,
//         bottom: bottomSpacing,
//         left: 4.0,
//       ),
//       child: Text(
//         title,
//         style: AppTextStyles.titleMedium(
//           context,
//           color: color,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
// }

// class DesktopSectionTitle extends StatelessWidget {
//   final String title;
//   final double topSpacing;
//   final double bottomSpacing;
//   final Color? color;

//   const DesktopSectionTitle(
//     this.title, {
//     super.key,
//     required this.topSpacing,
//     required this.bottomSpacing,
//     this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(
//         top: topSpacing,
//         bottom: bottomSpacing,
//         left: 4.0,
//       ),
//       child: Text(
//         title,
//         style: AppTextStyles.titleMedium(
//           context,
//           color: color ?? Colors.indigo.shade900,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
// }