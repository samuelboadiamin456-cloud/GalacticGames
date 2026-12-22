import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';
import '../../theme/clip_paths.dart';

/// Responsive Navbar - matches CSS .navbar
/// Desktop: Horizontal nav with clip-path background
/// Mobile: Hamburger menu with slide-down clip-path animation
class ResponsiveNavbar extends StatefulWidget {
  final List<NavItem> items;
  final Widget? logo;
  final List<Widget>? actions;
  final int gradientIndex;
  final VoidCallback? onMenuToggle;
  final bool isScrolled;

  const ResponsiveNavbar({
    super.key,
    required this.items,
    this.logo,
    this.actions,
    this.gradientIndex = 1,
    this.onMenuToggle,
    this.isScrolled = false,
  });

  @override
  State<ResponsiveNavbar> createState() => _ResponsiveNavbarState();
}

class _ResponsiveNavbarState extends State<ResponsiveNavbar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _heightAnimation;
  late Animation<double> _opacityAnimation;
  bool _isMenuOpen = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: GalacticTransitions.transitionNormal,
      vsync: this,
    );
    _heightAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: GalacticTransitions.cubicOut,
      ),
    );
    _opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );
  }

  void _toggleMenu() {
    setState(() {
      _isMenuOpen = !_isMenuOpen;
      if (_isMenuOpen) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
    widget.onMenuToggle?.call();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (widget.gradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];
    final isMobile = MediaQuery.of(context).size.width < 992;

    return Container(
      height: 80,
      decoration: BoxDecoration(
        gradient: widget.isScrolled
            ? LinearGradient(
                colors: [
                  GalacticColors.bgDarkPurple.withOpacity(0.95),
                  GalacticColors.bgPurple.withOpacity(0.95),
                ],
              )
            : null,
        boxShadow: widget.isScrolled
            ? [GalacticShadows.shadowCard]
            : null,
      ),
      child: Stack(
        children: [
          // Background with clip-path (desktop)
          if (!isMobile)
            ClipPath(
              clipper: NavbarSlideClipPath(),
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      GalacticColors.bgDarkPurple.withOpacity(0.9),
                      GalacticColors.bgPurple.withOpacity(0.9),
                    ],
                  ),
                ),
              ),
            ),

          // Navbar content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: GalacticSpacing.xl),
            child: Row(
              children: [
                // Logo
                widget.logo ??
                    ShaderMask(
                      shaderCallback: (bounds) => gradient.createShader(bounds),
                      child: Text(
                        'GALACTIC',
                        style: GalacticTypography.logoText,
                      ),
                    ),

                const SizedBox(width: GalacticSpacing.xxxl),

                // Desktop Navigation
                if (!isMobile)
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: widget.items
                          .asMap()
                          .entries
                          .map((entry) {
                            final index = entry.key;
                            final item = entry.value;
                            return _NavItemWidget(
                              item: item,
                              index: index,
                              isMobile: false,
                            );
                          })
                          .expand((widget) => [widget, const SizedBox(width: GalacticSpacing.lg)])
                          .take(widget.items.length * 2 - 1)
                          .toList(),
                    ),
                  ),

                // Actions (desktop)
                if (!isMobile && widget.actions != null)
                  Row(
                    children: widget.actions!,
                  ),

                // Mobile hamburger
                if (isMobile)
                  IconButton(
                    onPressed: _toggleMenu,
                    icon: AnimatedIcon(
                      icon: AnimatedIcons.menu_close,
                      progress: _animationController,
                      color: GalacticColors.pureWhite,
                      size: 28,
                    ),
                  ),
              ],
            ),
          ),

          // Mobile Menu Overlay
          if (isMobile)
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return ClipPath(
                  clipper: _MobileMenuClipper(_heightAnimation.value),
                  child: Container(
                    width: double.infinity,
                    color: GalacticColors.bgDarkPurple.withOpacity(0.98),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 100),
                        FadeTransition(
                          opacity: _opacityAnimation,
                          child: Column(
                            children: widget.items
                                .asMap()
                                .entries
                                .map((entry) {
                                  final index = entry.key;
                                  final item = entry.value;
                                  return _NavItemWidget(
                                    item: item,
                                    index: index,
                                    isMobile: true,
                                    onTap: _toggleMenu,
                                  );
                                })
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: GalacticSpacing.xl),
                        if (widget.actions != null)
                          FadeTransition(
                            opacity: _opacityAnimation,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: widget.actions!
                                  .map((action) => Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: GalacticSpacing.md),
                                        child: action,
                                      ))
                                  .toList(),
                            ),
                          ),
                        const SizedBox(height: GalacticSpacing.xl),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _NavItemWidget extends StatelessWidget {
  final NavItem item;
  final int index;
  final bool isMobile;
  final VoidCallback? onTap;

  const _NavItemWidget({
    required this.item,
    required this.index,
    required this.isMobile,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        item.onTap?.call();
        onTap?.call();
      },
      child: Text(
        item.label.toUpperCase(),
        style: isMobile
            ? GalacticTypography.navLinkMobile
            : GalacticTypography.navLinkDesktop,
      ),
    )
        .animate()
        .fadeIn(
          duration: GalacticTransitions.transitionNormal,
          curve: GalacticTransitions.cubicOut,
          delay: (100 * index).ms,
        )
        .slideY(begin: isMobile ? 0.3 : 0, end: 0, delay: (100 * index).ms);
  }
}

/// Mobile menu clipper with animated height
class _MobileMenuClipper extends CustomClipper<Path> {
  final double progress;

  _MobileMenuClipper(this.progress);

  @override
  Path getClip(Size size) {
    final path = Path();
    final height = size.height * progress;
    path.lineTo(0, height);
    path.lineTo(size.width, height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return oldClipper is _MobileMenuClipper && oldClipper.progress != progress;
  }
}

class NavItem {
  final String label;
  final VoidCallback? onTap;
  final bool isActive;

  const NavItem({
    required this.label,
    this.onTap,
    this.isActive = false,
  });
}