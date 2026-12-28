import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/pages/collection_page.dart';
import '../../presentation/pages/details_page.dart';
import '../../presentation/pages/discover_page.dart';
import '../../presentation/pages/home_page.dart';
import '../../presentation/pages/shell_page.dart';
import '../../data/repositories/collection_repository.dart';
import 'animated_branch_container.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final branchKeys = List.generate(
    5,
    (index) => GlobalKey<NavigatorState>(debugLabel: 'branch-$index'),
  );

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            ShellPage(navigationShell: navigationShell),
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
                path: '/home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: branchKeys[1],
            routes: [
              GoRoute(
                path: '/discover',
                builder: (context, state) => const DiscoverPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: branchKeys[2],
            routes: [
              GoRoute(
                path: '/favorites',
                builder: (context, state) =>
                    const CollectionPage(kind: CollectionKind.favorite),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: branchKeys[3],
            routes: [
              GoRoute(
                path: '/watchlist',
                builder: (context, state) =>
                    const CollectionPage(kind: CollectionKind.watchlist),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: branchKeys[4],
            routes: [
              GoRoute(
                path: '/account',
                builder: (context, state) =>
                    const _SimplePage(title: 'Account'),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/details/:uid',
        pageBuilder: (context, state) => _slidePage(
          state,
          DetailsPage(uid: state.pathParameters['uid'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) =>
            _slidePage(state, const _SimplePage(title: 'Settings')),
      ),
    ],
  );
});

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

class _SimplePage extends StatelessWidget {
  const _SimplePage({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title — implementation in progress')),
    );
  }
}
