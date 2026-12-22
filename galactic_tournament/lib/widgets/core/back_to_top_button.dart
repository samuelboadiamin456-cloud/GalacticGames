import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';
import '../../theme/clip_paths.dart';

/// Back to Top Button - matches CSS .back-top-btn
/// Features: Fixed position, gradient bg, clip-path-8, scroll listener
class BackToTopButton extends StatefulWidget {
  final ScrollController? scrollController;
  final int gradientIndex;
  final double scrollThreshold;
  final Duration animationDuration;

  const BackToTopButton({
    super.key,
    this.scrollController,
    this.gradientIndex = 1,
    this.scrollThreshold = 300,
    this.animationDuration = GalacticTransitions.transitionNormal,
  });

  @override
  State<BackToTopButton> createState() => _BackToTopButtonState();
}

class _BackToTopButtonState extends State<BackToTopButton>
    with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: GalacticTransitions.cubicOut,
      ),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: GalacticTransitions.cubicOut,
      ),
    );

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final isVisible = _scrollController.offset > widget.scrollThreshold;
    if (isVisible != _isVisible) {
      setState(() => _isVisible = isVisible);
      if (isVisible) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: GalacticTransitions.transitionSlow,
      curve: GalacticTransitions.cubicOut,
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (widget.gradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
        );
      },
      child: _isVisible
          ? Positioned(
              bottom: GalacticSpacing.xl,
              right: GalacticSpacing.xl,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _scrollToTop,
                  borderRadius: BorderRadius.circular(50),
                  child: ClipPath(
                    clipper: ClipPath8(),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        boxShadow: [
                          GalacticShadows.glowPurple,
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.keyboard_arrow_up,
                          color: GalacticColors.pureWhite,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

/// Wrapper that adds back-to-top button to any scrollable content
class ScrollableWithBackToTop extends StatelessWidget {
  final Widget child;
  final ScrollController? scrollController;
  final int gradientIndex;
  final double scrollThreshold;

  const ScrollableWithBackToTop({
    super.key,
    required this.child,
    this.scrollController,
    this.gradientIndex = 1,
    this.scrollThreshold = 300,
  });

  @override
  Widget build(BuildContext context) {
    final controller = scrollController ?? ScrollController();
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) => false,
          child: SingleChildScrollView(
            controller: controller,
            child: child,
          ),
        ),
        BackToTopButton(
          scrollController: controller,
          gradientIndex: gradientIndex,
          scrollThreshold: scrollThreshold,
        ),
      ],
    );
  }
}