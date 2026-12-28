/// Layer: Presentation (Feature widget)
/// Purpose: Search input for Discover with a Clear (✕) button that clears BOTH
/// the Riverpod query and the visible text inside the text box.
///
/// Why it is a `ConsumerStatefulWidget`:
/// A `TextField` without a controller cannot be programmatically emptied by a
/// button — the widget owns a `TextEditingController` and keeps it in sync with
/// `searchQueryProvider` using `ref.listen`.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:movie_showcase/core/responsive/responsive.dart';
import 'package:movie_showcase/features/discover/presentation/providers/discover_providers.dart';

class DiscoverSearchField extends ConsumerStatefulWidget {
  const DiscoverSearchField({super.key});

  @override
  ConsumerState<DiscoverSearchField> createState() =>
      _DiscoverSearchFieldState();
}

class _DiscoverSearchFieldState extends ConsumerState<DiscoverSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Syncs controller text when the query changes from somewhere other than
    // typing (e.g. tapping Clear, or tab state restored programmatically).
    ref.listen<String>(searchQueryProvider, (previous, next) {
      if (_controller.text != next) {
        _controller.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });

    final isQueryEmpty = ref.watch(searchQueryProvider).trim().isEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.horizontalPadding,
        4,
        context.horizontalPadding,
        12,
      ),
      child: TextField(
        controller: _controller,
        onChanged: ref.read(searchQueryProvider.notifier).set,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search movies, series, or genres',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: isQueryEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: () =>
                      ref.read(searchQueryProvider.notifier).clear(),
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
      ),
    );
  }
}
