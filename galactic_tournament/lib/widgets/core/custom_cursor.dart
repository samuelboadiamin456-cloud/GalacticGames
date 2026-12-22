import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';

/// Custom Cursor - matches CSS .cursor
/// Desktop-only cursor follower with scale animation on hover
class CustomCursor extends StatefulWidget {
  final Widget child;
  final Color cursorColor;
  final double cursorSize;
  final Duration followDuration;

  const CustomCursor({
    super.key,
    required this.child,
    this.cursorColor = GalacticColors.gradientPurple1,
    this.cursorSize = 32,
    this.followDuration = GalacticTransitions.transitionFast,
  });

  @override
  State<CustomCursor> createState() => _CustomCursorState();
}

class _CustomCursorState extends State<CustomCursor>
    with SingleTickerProviderStateMixin {
  Offset _cursorPosition = Offset.zero;
  bool _isHovering = false;
  bool _isVisible = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: GalacticTransitions.transitionFast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1, end: 2.5).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: GalacticTransitions.cubicOut,
      ),
    );
  }

  void _onPointerEnter(PointerEnterEvent event) {
    setState(() {
      _isHovering = true;
      _isVisible = true;
    });
    _animationController.forward();
  }

  void _onPointerExit(PointerExitEvent event) {
    setState(() {
      _isHovering = false;
    });
    _animationController.reverse();
  }

  void _onPointerMove(PointerMoveEvent event) {
    setState(() {
      _cursorPosition = event.localPosition;
      _isVisible = true;
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Only show custom cursor on desktop/web
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Listener(
      onPointerEnter: _onPointerEnter,
      onPointerExit: _onPointerExit,
      onPointerMove: _onPointerMove,
      child: Stack(
        children: [
          widget.child,
          if (isDesktop && _isVisible)
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Positioned(
                  left: _cursorPosition.dx - (widget.cursorSize * _scaleAnimation.value) / 2,
                  top: _cursorPosition.dy - (widget.cursorSize * _scaleAnimation.value) / 2,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                );
              },
              child: Container(
                width: widget.cursorSize,
                height: widget.cursorSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.cursorColor,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Custom Cursor Zone - widget that triggers cursor scale when hovered
class CustomCursorZone extends StatelessWidget {
  final Widget child;
  final bool scaleOnHover;

  const CustomCursorZone({
    super.key,
    required this.child,
    this.scaleOnHover = true,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      child: child,
    );
  }
}