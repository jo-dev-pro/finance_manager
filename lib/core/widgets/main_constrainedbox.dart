import 'package:flutter/material.dart';

import '../utils/responsive_extension.dart';

class MainConstrainedBox extends StatelessWidget {
  const MainConstrainedBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.desktopWidthSize),
        child: Padding(
          padding: EdgeInsets.only(
            top:
                context.isWindowsExe
                    ? 32.0
                    : context.isMobile
                    ? 0
                    : 32.0,
            left: 12,
            right: 12,
          ),
          child: child,
        ),
      ),
    );
  }
}
