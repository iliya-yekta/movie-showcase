/// Layer: Presentation (Navigation shell)
/// Purpose: Wraps the active tab content (`navigationShell`) in either:
/// - a bottom `NavigationBar` on phones (`context.usesBottomNavigation`), or
/// - a side `NavigationRail` on tablets, laptops, and desktops.
///
/// Stateless because all navigation state is owned by GoRouter's
/// `StatefulNavigationShell`, not by this widget.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:movie_showcase/core/constants/asset_paths.dart';
import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/features/shell/presentation/widgets/app_destinations.dart';

class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    // Tapping the already-active tab resets it to its root location; tapping a
    // different tab keeps that tab's previous stack/scroll position.
    void onSelect(int index) {
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
    }

    if (context.usesBottomNavigation) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: onSelect,
          destinations: [
            for (final item in appDestinations) item.toNavigationDestination(),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: context.isLaptop || context.isDesktop,
            minExtendedWidth: 210,
            leading: Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 18),
              child: Image.asset(AssetPaths.appLogo, width: 44, height: 44),
            ),
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: onSelect,
            destinations: [
              for (final item in appDestinations)
                item.toNavigationRailDestination(),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}
