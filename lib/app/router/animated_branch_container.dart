import 'package:flutter/material.dart';

/// App-level widget that keeps all 5 bottom-nav/rail branches alive in memory
/// while sliding horizontally between them.
///
/// Why three wrappers (`Offstage`, `TickerMode`, `IgnorePointer`)?
/// - `Offstage`: hidden tabs stay in the tree (preserving scroll position and
///   search state) but are not painted.
/// - `TickerMode(enabled: isCurrent)`: stops hidden tabs' animations (spinners,
///   transitions) from consuming CPU/battery while invisible.
/// - `IgnorePointer(ignoring: !isCurrent)`: during the slide, taps only land on
///   the active tab, never on the outgoing one underneath.
class AnimatedBranchContainer extends StatefulWidget {
  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<AnimatedBranchContainer> createState() =>
      _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<AnimatedBranchContainer>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 260);

  late final AnimationController _controller;
  late Animation<Offset> _incoming;
  late Animation<Offset> _outgoing;

  /// Index of the tab that was visible right before the transition started.
  int? _previousIndex;

  /// `1` when moving to a higher tab index (slides from right), `-1` when moving
  /// back to a lower tab index (slides from left) — like turning book pages.
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    // Start at `value = 1` (completed) so the first frame renders in place
    // without playing an entrance animation on app launch.
    _controller = AnimationController(vsync: this, duration: _duration)
      ..value = 1
      ..addStatusListener(_handleAnimationStatus);
    _setAnimations();
  }

  @override
  void didUpdateWidget(covariant AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _previousIndex = oldWidget.currentIndex;
      _direction = widget.currentIndex >= oldWidget.currentIndex ? 1 : -1;
      _setAnimations();
      _controller.forward(from: 0);
    }
  }

  void _handleAnimationStatus(AnimationStatus status) {
    // Rebuild once after finishing so the outgoing tab gets `Offstage`d again.
    if (status == AnimationStatus.completed && mounted) setState(() {});
  }

  void _setAnimations() {
    _incoming = Tween<Offset>(
      begin: Offset(.08 * _direction, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _outgoing = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(-.04 * _direction, 0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var index = 0; index < widget.children.length; index++)
          _buildBranch(index),
      ],
    );
  }

  Widget _buildBranch(int index) {
    final isCurrent = index == widget.currentIndex;
    final isPrevious = index == _previousIndex;
    final shouldShow = isCurrent || (isPrevious && _controller.isAnimating);

    return Offstage(
      offstage: !shouldShow,
      child: TickerMode(
        enabled: isCurrent,
        child: IgnorePointer(
          ignoring: !isCurrent,
          child: AnimatedBuilder(
            animation: _controller,
            child: widget.children[index],
            builder: (context, child) {
              if (isCurrent) {
                return SlideTransition(position: _incoming, child: child);
              }
              if (isPrevious && _controller.isAnimating) {
                return SlideTransition(position: _outgoing, child: child);
              }
              return child!;
            },
          ),
        ),
      ),
    );
  }
}
