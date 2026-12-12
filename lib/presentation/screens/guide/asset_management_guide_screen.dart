import 'package:flutter/material.dart';

import '../../../core/utils/responsive_extension.dart';
import 'responsive_screens/desktop_asset_management_guide_screen.dart';
import 'responsive_screens/mobile_asset_management_guide_screen.dart';

class AssetManagementGuideScreen extends StatelessWidget {
  const AssetManagementGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) {
      return const MobileAssetManagementGuideScreen();
    }

    return const DesktopAssetManagementGuideScreen();
  }
}