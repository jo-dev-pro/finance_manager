import 'package:flutter/material.dart';

import 'responsive_extension.dart';

/// 모바일 / 태블릿 / 데스크톱(윈도우)별 폰트 크기 및 색상 지정 스타일 모음
abstract final class AppTextStyles {
  static double _pickSize(
    BuildContext context, {
    required double mobile,
    required double tablet,
    required double desktop,
    bool treatWindowsAsDesktop = false,
  }) {
    if (context.isDesktop || (treatWindowsAsDesktop && context.isWindowsExe)) {
      return desktop;
    }
    if (context.isTablet) {
      return tablet;
    }
    return mobile;
  }

  /// 폰트크기 다르게 조정해서 사용예
      // Text(
      //               'FINANCE',
      //               style: AppTextStyles.caption(
      //                 context,
      //                 color: Colors.indigo.shade800,
      //                 fontWeight: FontWeight.bold,
      //               ).copyWith(letterSpacing: 1.1, fontSize: 11),
      //             ),

  /// 큰 제목 (모바일 20 / 태블릿 22 / 데스크톱 24)
  static TextStyle titleLarge(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    bool treatWindowsAsDesktop = false,
  }) {
    return TextStyle(
      fontSize: _pickSize(
        context,
        mobile: 20,
        tablet: 22,
        desktop: 24,
        treatWindowsAsDesktop: treatWindowsAsDesktop,
      ),
      fontWeight: fontWeight ?? FontWeight.w700,
      height: 1.3,
      letterSpacing: -0.3,
      color: color ?? context.onSurfaceColor,
    );
  }

  /// 소제목 / 카드 제목 (모바일 15 / 태블릿 16 / 데스크톱 17)
  static TextStyle titleMedium(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    bool treatWindowsAsDesktop = false,
  }) {
    return TextStyle(
      fontSize: _pickSize(
        context,
        mobile: 15,
        tablet: 16,
        desktop: 17,
        treatWindowsAsDesktop: treatWindowsAsDesktop,
      ),
      fontWeight: fontWeight ?? FontWeight.w600,
      height: 1.35,
      color: color ?? context.onSurfaceColor,
    );
  }

  /// 일반 본문 (모바일 13.5 / 태블릿 14.5 / 데스크톱 15)
  static TextStyle body(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    bool treatWindowsAsDesktop = false,
  }) {
    return TextStyle(
      fontSize: _pickSize(
        context,
        mobile: 13.5,
        tablet: 14.5,
        desktop: 15,
        treatWindowsAsDesktop: treatWindowsAsDesktop,
      ),
      fontWeight: fontWeight ?? FontWeight.w400,
      height: 1.45,
      color: color ?? context.onSurfaceColor,
    );
  }

  /// 보조 설명 / 캡션 (모바일 12 / 태블릿 12.5 / 데스크톱 13)
  static TextStyle caption(
    BuildContext context, {
    Color? color,
    FontWeight? fontWeight,
    bool treatWindowsAsDesktop = false,
  }) {
    return TextStyle(
      fontSize: _pickSize(
        context,
        mobile: 12,
        tablet: 12.5,
        desktop: 13,
        treatWindowsAsDesktop: treatWindowsAsDesktop,
      ),
      fontWeight: fontWeight ?? FontWeight.w400,
      height: 1.35,
      color: color ?? context.unselectedColor,
    );
  }

  /// 숫자 / 금액 표시용 (고정폭 숫자 `tabularFigures`)
  static TextStyle number(
    BuildContext context, {
    Color? color,
    bool emphasized = false,  // 강조(더 크게)
    FontWeight? fontWeight,
    bool treatWindowsAsDesktop = false,
  }) {
    final double mobileSize = emphasized ? 18 : 14;
    final double tabletSize = emphasized ? 20 : 15;
    final double desktopSize = emphasized ? 22 : 16; 

    return TextStyle(
      fontSize: _pickSize(
        context,
        mobile: mobileSize,
        tablet: tabletSize,
        desktop: desktopSize,
        treatWindowsAsDesktop: treatWindowsAsDesktop,
      ),
      fontWeight: fontWeight ?? FontWeight.w700,
      height: 1.2,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? (emphasized ? context.primaryColor : context.onSurfaceColor),
    );
  }
}