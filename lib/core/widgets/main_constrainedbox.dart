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
          padding: EdgeInsets.fromLTRB(
            16.0,
            context.isWindowsExe ? 16.0 : 0.0,
            16.0,
            0.0,
          ),
          child: child,
        ),
      ),
    );
  }
}