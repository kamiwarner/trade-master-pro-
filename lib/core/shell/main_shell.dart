import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../theme/app_theme.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  static const _tabs = [
    _TabItem(icon: Icons.dashboard_rounded,       label: 'Dashboard', route: AppRoutes.dashboard),
    _TabItem(icon: Icons.candlestick_chart_rounded, label: 'Market',  route: AppRoutes.liveMarket),
    _TabItem(icon: Icons.psychology_rounded,       label: 'AI',       route: AppRoutes.aiAnalysis),
    _TabItem(icon: Icons.camera_alt_rounded,       label: 'Camera',   route: AppRoutes.cameraAi),
    _TabItem(icon: Icons.newspaper_rounded,        label: 'News',     route: AppRoutes.news),
    _TabItem(icon: Icons.settings_rounded,         label: 'Settings', route: AppRoutes.settings),
  ];

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final idx = _tabs.indexWhere((t) => location.startsWith(t.route));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _selectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (i) => context.go(_tabs[i].route),
          items: _tabs
              .map((t) => BottomNavigationBarItem(
                    icon: Icon(t.icon),
                    label: t.label,
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;
}
