/// Layer: Presentation (Navigation metadata)
/// Purpose: Single source of truth for the five main tabs (Home, Discover,
/// Favorites, Watchlist, Account).
///
/// Previously `ShellPage` built two separate lists — one for `NavigationBar` and
/// one for `NavigationRail` — which had to be kept in sync manually. Now both are
/// generated from `appDestinations`.
library;

import 'package:flutter/material.dart';

import 'package:movie_showcase/app/router/route_paths.dart';

class AppDestination {
  const AppDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.routePath,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Base route of this tab's branch (used for reference/deep links).
  final String routePath;

  NavigationDestination toNavigationDestination() {
    return NavigationDestination(
      icon: Icon(icon),
      selectedIcon: Icon(selectedIcon),
      label: label,
    );
  }

  NavigationRailDestination toNavigationRailDestination() {
    return NavigationRailDestination(
      icon: Icon(icon),
      selectedIcon: Icon(selectedIcon),
      label: Text(label),
    );
  }
}

/// Order MUST match the branch order in `app/router/app_router.dart` because
/// `StatefulNavigationShell.goBranch(index)` switches by index.
const appDestinations = <AppDestination>[
  AppDestination(
    label: 'Home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
    routePath: RoutePaths.home,
  ),
  AppDestination(
    label: 'Discover',
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore_rounded,
    routePath: RoutePaths.discover,
  ),
  AppDestination(
    label: 'Favorites',
    icon: Icons.favorite_outline_rounded,
    selectedIcon: Icons.favorite_rounded,
    routePath: RoutePaths.favorites,
  ),
  AppDestination(
    label: 'Watchlist',
    icon: Icons.bookmark_outline_rounded,
    selectedIcon: Icons.bookmark_rounded,
    routePath: RoutePaths.watchlist,
  ),
  AppDestination(
    label: 'Account',
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    routePath: RoutePaths.account,
  ),
];
