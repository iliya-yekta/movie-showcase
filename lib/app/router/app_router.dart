/// Layer: App (Router / Composition Root)
/// Purpose: Defines all routes and their slide page transitions.
///
/// Lives in `lib/app/` (not `core/`) on purpose: `core/` never imports feature
/// pages, whereas the router's job IS to know which page belongs to each URL.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:movie_showcase/app/router/animated_branch_container.dart';
import 'package:movie_showcase/app/router/route_paths.dart';
import 'package:movie_showcase/features/account/presentation/pages/account_page.dart';
import 'package:movie_showcase/features/collections/domain/entities/collection_kind.dart';
import 'package:movie_showcase/features/collections/presentation/pages/collection_page.dart';
import 'package:movie_showcase/features/details/presentation/pages/details_page.dart';
import 'package:movie_showcase/features/discover/presentation/pages/discover_page.dart';
import 'package:movie_showcase/features/home/presentation/pages/home_page.dart';
import 'package:movie_showcase/features/settings/presentation/pages/settings_page.dart';
import 'package:movie_showcase/features/shell/presentation/pages/shell_page.dart';

/// Provides one long-lived [GoRouter] instance.
///
/// Navigator keys are created inside this provider (which is not autoDispose)
/// so the router and its navigation stacks are never accidentally recreated on
/// unrelated widget rebuilds.
final appRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  const branchCount = 5;
  final branchKeys = List.generate(
    branchCount,
    (index) => GlobalKey<NavigatorState>(debugLabel: 'branch-$index'),
  );

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: RoutePaths.home,
    routes: [
      // StatefulShellRoute gives each tab its own Navigator (so scroll position
      // and pushed routes per tab survive switching tabs).
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            ShellPage(navigationShell: navigationShell),
        // Swaps the default IndexedStack for our sliding container.
        navigatorContainerBuilder: (context, navigationShell, children) =>
            AnimatedBranchContainer(
              currentIndex: navigationShell.currentIndex,
              children: children,
            ),
        branches: [
          StatefulShellBranch(
            navigatorKey: branchKeys[0],
            routes: [
              GoRoute(
                path: RoutePaths.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: branchKeys[1],
            routes: [
              GoRoute(
                path: RoutePaths.discover,
                builder: (context, state) => const DiscoverPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: branchKeys[2],
            routes: [
              GoRoute(
                path: RoutePaths.favorites,
                builder: (context, state) =>
                    const CollectionPage(kind: CollectionKind.favorite),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: branchKeys[3],
            routes: [
              GoRoute(
                path: RoutePaths.watchlist,
                builder: (context, state) =>
                    const CollectionPage(kind: CollectionKind.watchlist),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: branchKeys[4],
            routes: [
              GoRoute(
                path: RoutePaths.account,
                builder: (context, state) => const AccountPage(),
              ),
            ],
          ),
        ],
      ),
      // Full-screen routes outside the shell (no bottom nav / rail shown).
      GoRoute(
        path: RoutePaths.detailsPattern,
        pageBuilder: (context, state) => _slidePage(
          state,
          DetailsPage(uid: state.pathParameters[RoutePaths.uidParam] ?? ''),
        ),
      ),
      GoRoute(
        path: RoutePaths.settings,
        pageBuilder: (context, state) =>
            _slidePage(state, const SettingsPage()),
      ),
    ],
  );
});

/// Slide + subtle fade transition for pushing full-screen pages (Details, Settings).
CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final slide = Tween<Offset>(
        begin: const Offset(.06, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

      return FadeTransition(
        opacity: animation,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}
