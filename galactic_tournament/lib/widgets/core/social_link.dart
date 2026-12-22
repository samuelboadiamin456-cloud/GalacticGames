import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';
import '../../theme/clip_paths.dart';

/// Social Link - matches CSS .social-link
/// Features: Circle clip-path-8, gradient background, hover scale + glow
class SocialLink extends StatefulWidget {
  final IconData icon;
  final int gradientIndex; // 1-10
  final VoidCallback? onTap;
  final double size;
  final double iconSize;

  const SocialLink({
    super.key,
    required this.icon,
    this.gradientIndex = 1,
    this.onTap,
    this.size = 44,
    this.iconSize = 20,
  });

  @override
  State<SocialLink> createState() => _SocialLinkState();
}

class _SocialLinkState extends State<SocialLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (widget.gradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: GalacticTransitions.transitionFast,
          curve: GalacticTransitions.cubicOut,
          width: widget.size * (_isHovered ? 1.15 : 1.0),
          height: widget.size * (_isHovered ? 1.15 : 1.0),
          child: ClipPath(
            clipper: ClipPath8(), // Circle clip-path
            child: Container(
              decoration: BoxDecoration(
                gradient: gradient,
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: gradient.colors.first.withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ]
                    : [
                        GalacticShadows.shadowButton,
                      ],
              ),
              child: Center(
                child: Icon(
                  widget.icon,
                  size: widget.iconSize,
                  color: GalacticColors.pureWhite,
                ),
              ),
            ),
          ),
        )
            .animate(target: _isHovered ? 1 : 0)
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.15, 1.15),
              duration: GalacticTransitions.transitionFast,
              curve: GalacticTransitions.cubicOut,
            ),
      ),
    );
  }
}

/// Social Links Row - horizontal list of social links
class SocialLinksRow extends StatelessWidget {
  final List<SocialLinkData> links;
  final MainAxisAlignment mainAxisAlignment;
  final double spacing;

  const SocialLinksRow({
    super.key,
    required this.links,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.spacing = GalacticSpacing.md,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      children: links
          .asMap()
          .entries
          .map((entry) {
            final index = entry.key;
            final data = entry.value;
            return SocialLink(
              icon: data.icon,
              gradientIndex: data.gradientIndex,
              onTap: data.onTap,
            )
                .animate()
                .fadeIn(
                  duration: GalacticTransitions.transitionNormal,
                  curve: GalacticTransitions.cubicOut,
                  delay: (100 * index).ms,
                )
                .slideY(begin: 0.3, end: 0, delay: (100 * index).ms);
          })
          .expand((widget) => [widget, SizedBox(width: spacing)])
          .take(links.length * 2 - 1)
          .toList(),
    );
  }
}

class SocialLinkData {
  final IconData icon;
  final int gradientIndex;
  final VoidCallback? onTap;

  const SocialLinkData({
    required this.icon,
    this.gradientIndex = 1,
    this.onTap,
  });
}