import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/onpop_invoked_provider.dart';
import '../../core/utils/app_text_styles.dart';
import '../../core/utils/responsive_extension.dart';

class ResponsiveScaffold extends ConsumerStatefulWidget {
  const ResponsiveScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<ResponsiveScaffold> createState() => _ResponsiveScaffoldState();
}

class _ResponsiveScaffoldState extends ConsumerState<ResponsiveScaffold> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _initialized) return;
      _initialized = true;
      ref.read(jOnPopInvokedProvider.notifier).reset();
      if (widget.navigationShell.currentIndex != 0) {
        widget.navigationShell.goBranch(0, initialLocation: true);
      }
    });
  }

  void _onDestinationSelected(int index) {
    widget.navigationShell.goBranch(index, initialLocation: true);
  }

  @override
  Widget build(BuildContext context) {
    final indigoPrimary = Colors.indigo.shade600;
    final indigoIndicator = Colors.indigo.shade600.withValues(alpha: 0.12);

    final selectedLabelStyle = AppTextStyles.caption(
      context,
      color: indigoPrimary,
      fontWeight: FontWeight.bold,
    );
    final unselectedLabelStyle = AppTextStyles.caption(
      context,
      color: Colors.grey.shade600,
      fontWeight: FontWeight.w500,
    );

    const destinations = [
      NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: '대시보드',
      ),
      NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet),
        label: '은행',
      ),
      NavigationDestination(
        icon: Icon(Icons.candlestick_chart_outlined),
        selectedIcon: Icon(Icons.candlestick_chart),
        label: '증권',
      ),
      NavigationDestination(
        icon: Icon(Icons.savings_outlined),
        selectedIcon: Icon(Icons.savings),
        label: '연금',
      ),
      NavigationDestination(
        icon: Icon(Icons.menu_outlined),
        selectedIcon: Icon(Icons.menu),
        label: '전체',
      ),
    ];

    if (context.isMobile) {
      return Scaffold(
        body: widget.navigationShell,
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: context.backgroundColor,
            indicatorColor: indigoIndicator,
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return IconThemeData(color: indigoPrimary, size: 24);
              }
              return IconThemeData(color: Colors.grey.shade600, size: 22);
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return selectedLabelStyle;
              }
              return unselectedLabelStyle;
            }),
          ),
          child: NavigationBar(
            selectedIndex: widget.navigationShell.currentIndex,
            onDestinationSelected: _onDestinationSelected,
            destinations: destinations,
          ),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            backgroundColor:context.backgroundColor,
            minWidth: 168,
            labelType: NavigationRailLabelType.all,
            selectedIndex: widget.navigationShell.currentIndex,
            onDestinationSelected: _onDestinationSelected,
            indicatorColor: indigoIndicator,
            leading: Padding(
              padding: const EdgeInsets.only(top: 28.0, bottom: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.indigo.shade100),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/logos/finance.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'FINANCE',
                    style: AppTextStyles.caption(
                      context,
                      color: Colors.indigo.shade800,
                      fontWeight: FontWeight.bold,
                    ).copyWith(letterSpacing: 1.1, fontSize: 11),
                  ),
                ],
              ),
            ),
            selectedIconTheme: IconThemeData(
              color: indigoPrimary,
              size: 23,
            ),
            unselectedIconTheme: IconThemeData(
              color: Colors.grey.shade600,
              size: 21,
            ),
            selectedLabelTextStyle: selectedLabelStyle,
            unselectedLabelTextStyle: unselectedLabelStyle,
            destinations: destinations
                .map(
                  (d) => NavigationRailDestination(
                    icon: d.icon,
                    selectedIcon: d.selectedIcon,
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(d.label),
                    ),
                  ),
                )
                .toList(),
          ),
          VerticalDivider(
            thickness: 1,
            width: 1,
            color: Colors.indigo.shade100,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: widget.navigationShell,
            ),
          ),
        ],
      ),
    );
  }
}