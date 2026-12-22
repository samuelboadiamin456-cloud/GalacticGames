import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';

/// RevealOnScroll - matches CSS [data-reveal] scroll animations
/// Supports: fade, slide-up, slide-down, slide-left, slide-right, zoom, flip
enum RevealType {
  fade,
  slideUp,
  slideDown,
  slideLeft,
  slideRight,
  zoom,
  flipX,
  flipY,
}

/// Direction for slide animations
enum RevealDirection {
  up,
  down,
  left,
  right,
}

/// Widget that animates into view when scrolled into viewport
/// Matches CSS: .reveal.active { opacity: 1; transform: translateY(0); }
class RevealOnScroll extends StatefulWidget {
  final Widget child;
  final RevealType revealType;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final double threshold; // 0.0 to 1.0 - when to trigger (portion visible)
  final bool once; // Only animate once
  final bool maintainState; // Keep animation state after scroll away

  const RevealOnScroll({
    super.key,
    required this.child,
    this.revealType = RevealType.slideUp,
    this.delay = Duration.zero,
    this.duration = GalacticTransitions.transitionSlow,
    this.curve = GalacticTransitions.cubicOut,
    this.threshold = 0.1,
    this.once = true,
    this.maintainState = false,
  });

  /// Factory for common reveal types matching CSS classes
  const RevealOnScroll.fade({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = GalacticTransitions.transitionNormal,
    this.curve = GalacticTransitions.cubicOut,
    this.threshold = 0.1,
    this.once = true,
    this.maintainState = false,
  }) : revealType = RevealType.fade;

  const RevealOnScroll.slideUp({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = GalacticTransitions.transitionSlow,
    this.curve = GalacticTransitions.cubicOut,
    this.threshold = 0.1,
    this.once = true,
    this.maintainState = false,
  }) : revealType = RevealType.slideUp;

  const RevealOnScroll.slideDown({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = GalacticTransitions.transitionSlow,
    this.curve = GalacticTransitions.cubicOut,
    this.threshold = 0.1,
    this.once = true,
    this.maintainState = false,
  }) : revealType = RevealType.slideDown;

  const RevealOnScroll.slideLeft({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = GalacticTransitions.transitionSlow,
    this.curve = GalacticTransitions.cubicOut,
    this.threshold = 0.1,
    this.once = true,
    this.maintainState = false,
  }) : revealType = RevealType.slideLeft;

  const RevealOnScroll.slideRight({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = GalacticTransitions.transitionSlow,
    this.curve = GalacticTransitions.cubicOut,
    this.threshold = 0.1,
    this.once = true,
    this.maintainState = false,
  }) : revealType = RevealType.slideRight;

  const RevealOnScroll.zoom({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = GalacticTransitions.transitionSlow,
    this.curve = GalacticTransitions.cubicOut,
    this.threshold = 0.1,
    this.once = true,
    this.maintainState = false,
  }) : revealType = RevealType.zoom;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _hasTriggered = false;
  bool _isVisible = false;
  RenderBox? _renderBox;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
    // Check visibility after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVisibility();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _checkVisibility() {
    if (!mounted) return;

    _renderBox = context.findRenderObject() as RenderBox?;
    if (_renderBox == null) return;

    final position = _renderBox!.localToGlobal(Offset.zero);
    final size = _renderBox!.size;
    final screenHeight = MediaQuery.of(context).size.height;

    // Calculate how much of the widget is visible
    final widgetTop = position.dy;
    final widgetBottom = position.dy + size.height;
    final viewportTop = 0.0;
    final viewportBottom = screenHeight;

    double visibleHeight = 0;
    if (widgetBottom > viewportTop && widgetTop < viewportBottom) {
      visibleHeight = (widgetBottom.clamp(viewportTop, viewportBottom) -
              widgetTop.clamp(viewportTop, viewportBottom))
          .abs();
    }

    final visibilityRatio = size.height > 0
        ? visibleHeight / size.height
        : 0.0;

    final wasVisible = _isVisible;
    _isVisible = visibilityRatio >= widget.threshold;

    // Trigger animation when becoming visible
    if (_isVisible && !wasVisible && !_hasTriggered) {
      _triggerAnimation();
    }

    // Handle maintainState or once=false
    if (!_isVisible && wasVisible) {
      if (!widget.maintainState && !widget.once) {
        _controller.reverse();
        _hasTriggered = false;
      }
    }

    // Schedule next check if still not triggered or if not maintaining state
    if (!_hasTriggered || !widget.maintainState) {
      Future.delayed(const Duration(milliseconds: 100), _checkVisibility);
    }
  }

  void _triggerAnimation() {
    if (_hasTriggered && widget.once) return;

    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
        _hasTriggered = true;
      }
    });
  }

  Widget _buildAnimatedChild(Widget child) {
    switch (widget.revealType) {
      case RevealType.fade:
        return FadeTransition(
          opacity: _animation,
          child: child,
        );

      case RevealType.slideUp:
        return SlideTransition(
          position: _animation.drive(
            Tween<Offset>(
              begin: const Offset(0, 0.5),
              end: Offset.zero,
            ),
          ),
          child: FadeTransition(
            opacity: _animation,
            child: child,
          ),
        );

      case RevealType.slideDown:
        return SlideTransition(
          position: _animation.drive(
            Tween<Offset>(
              begin: const Offset(0, -0.5),
              end: Offset.zero,
            ),
          ),
          child: FadeTransition(
            opacity: _animation,
            child: child,
          ),
        );

      case RevealType.slideLeft:
        return SlideTransition(
          position: _animation.drive(
            Tween<Offset>(
              begin: const Offset(0.5, 0),
              end: Offset.zero,
            ),
          ),
          child: FadeTransition(
            opacity: _animation,
            child: child,
          ),
        );

      case RevealType.slideRight:
        return SlideTransition(
          position: _animation.drive(
            Tween<Offset>(
              begin: const Offset(-0.5, 0),
              end: Offset.zero,
            ),
          ),
          child: FadeTransition(
            opacity: _animation,
            child: child,
          ),
        );

      case RevealType.zoom:
        return ScaleTransition(
          scale: _animation.drive(
            Tween<double>(begin: 0.8, end: 1.0),
          ),
          child: FadeTransition(
            opacity: _animation,
            child: child,
          ),
        );

      case RevealType.flipX:
        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(_animation.value * 3.14159),
              child: Opacity(
                opacity: _animation.value,
                child: child,
              ),
            );
          },
          child: child,
        );

      case RevealType.flipY:
        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(_animation.value * 3.14159),
              child: Opacity(
                opacity: _animation.value,
                child: child,
              ),
            );
          },
          child: child,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // If already triggered and maintaining state, show child directly
    if (_hasTriggered && widget.maintainState) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return _buildAnimatedChild(widget.child);
      },
    );
  }
}

/// Staggered reveal for lists/grids - each item animates with increasing delay
class StaggeredReveal extends StatelessWidget {
  final List<Widget> children;
  final RevealType revealType;
  final Duration baseDelay;
  final Duration staggerDelay;
  final Duration duration;
  final Curve curve;
  final double threshold;
  final Axis scrollDirection;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;

  const StaggeredReveal({
    super.key,
    required this.children,
    this.revealType = RevealType.slideUp,
    this.baseDelay = Duration.zero,
    this.staggerDelay = const Duration(milliseconds: 100),
    this.duration = GalacticTransitions.transitionSlow,
    this.curve = GalacticTransitions.cubicOut,
    this.threshold = 0.1,
    this.scrollDirection = Axis.vertical,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
  });

  @override
  Widget build(BuildContext context) {
    if (scrollDirection == Axis.vertical) {
      return Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisAlignment: mainAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children.asMap().entries.map((entry) {
          final index = entry.key;
          final child = entry.value;
          return RevealOnScroll(
            revealType: revealType,
            delay: baseDelay + (staggerDelay * index),
            duration: duration,
            curve: curve,
            threshold: threshold,
            child: child,
          );
        }).toList(),
      );
    } else {
      return Row(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisAlignment: mainAxisAlignment,
        mainAxisSize: mainAxisSize,
        children: children.asMap().entries.map((entry) {
          final index = entry.key;
          final child = entry.value;
          return RevealOnScroll(
            revealType: revealType,
            delay: baseDelay + (staggerDelay * index),
            duration: duration,
            curve: curve,
            threshold: threshold,
            child: child,
          );
        }).toList(),
      );
    }
  }
}

/// Scroll notification listener for manual scroll-based animations
/// Use for custom effects like parallax, navbar hide/show, etc.
class ScrollAnimationListener extends StatefulWidget {
  final Widget child;
  final void Function(ScrollNotification notification)? onScroll;
  final void Function(bool isScrolled)? onScrolledPastThreshold;
  final double scrollThreshold;

  const ScrollAnimationListener({
    super.key,
    required this.child,
    this.onScroll,
    this.onScrolledPastThreshold,
    this.scrollThreshold = 100,
  });

  @override
  State<ScrollAnimationListener> createState() => _ScrollAnimationListenerState();
}

class _ScrollAnimationListenerState extends State<ScrollAnimationListener> {
  bool _hasScrolledPastThreshold = false;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        widget.onScroll?.call(notification);

        if (widget.onScrolledPastThreshold != null) {
          final metrics = notification.metrics;
          final hasScrolled = metrics.pixels > widget.scrollThreshold;
          if (hasScrolled != _hasScrolledPastThreshold) {
            _hasScrolledPastThreshold = hasScrolled;
            widget.onScrolledPastThreshold?.call(hasScrolled);
          }
        }
        return false; // Allow notification to continue bubbling
      },
      child: widget.child,
    );
  }
}