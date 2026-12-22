import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';

/// Section Header - matches CSS .section-subtitle + .section-title
/// Features: Uppercase subtitle with purple accent, gradient underline on title
class SectionHeader extends StatelessWidget {
  final String subtitle;
  final String title;
  final int subtitleGradientIndex; // 1-10 for gradient
  final int titleGradientIndex; // 1-10 for gradient
  final double? subtitleLetterSpacing;
  final double? titleLetterSpacing;
  final CrossAxisAlignment crossAxisAlignment;
  final EdgeInsetsGeometry? padding;

  const SectionHeader({
    super.key,
    required this.subtitle,
    required this.title,
    this.subtitleGradientIndex = 1,
    this.titleGradientIndex = 1,
    this.subtitleLetterSpacing,
    this.titleLetterSpacing,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleGradient = GalacticButton._gradients[
        (subtitleGradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];
    final titleGradient = GalacticButton._gradients[
        (titleGradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        // Subtitle with gradient text
        ShaderMask(
          shaderCallback: (bounds) => subtitleGradient.createShader(bounds),
          child: Text(
            subtitle.toUpperCase(),
            style: GalacticTypography.sectionSubtitle.copyWith(
              letterSpacing: subtitleLetterSpacing ?? 5,
            ),
            textAlign: TextAlign.center,
          ),
        )
            .animate()
            .fadeIn(
              duration: GalacticTransitions.transitionNormal,
              curve: GalacticTransitions.cubicOut,
            )
            .slideY(begin: 0.3, end: 0),

        const SizedBox(height: GalacticSpacing.sm),

        // Title with gradient underline
        Stack(
          alignment: Alignment.bottomCenter,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => titleGradient.createShader(bounds),
              child: Text(
                title.toUpperCase(),
                style: GalacticTypography.sectionTitle.copyWith(
                  letterSpacing: titleLetterSpacing ?? 2,
                ),
                textAlign: TextAlign.center,
              ),
            )
                .animate()
                .fadeIn(
                  duration: GalacticTransitions.transitionNormal,
                  curve: GalacticTransitions.cubicOut,
                  delay: 200.ms,
                )
                .slideY(begin: 0.3, end: 0),

            // Gradient underline
            Positioned(
              bottom: -8,
              child: Container(
                width: 80,
                height: 4,
                decoration: BoxDecoration(
                  gradient: titleGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
                  .animate()
                  .scaleX(
                    duration: GalacticTransitions.transitionSlow,
                    curve: GalacticTransitions.cubicOut,
                    delay: 400.ms,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Compact section header for smaller sections
class CompactSectionHeader extends StatelessWidget {
  final String title;
  final int gradientIndex;
  final VoidCallback? onViewAllPressed;
  final String viewAllText;

  const CompactSectionHeader({
    super.key,
    required this.title,
    this.gradientIndex = 1,
    this.onViewAllPressed,
    this.viewAllText = 'View All',
  });

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (gradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => gradient.createShader(bounds),
          child: Text(
            title.toUpperCase(),
            style: GalacticTypography.titleLarge.copyWith(
              letterSpacing: 2,
            ),
          ),
        )
            .animate()
            .fadeIn(
              duration: GalacticTransitions.transitionNormal,
              curve: GalacticTransitions.cubicOut,
            )
            .slideX(begin: -0.3, end: 0),

        if (onViewAllPressed != null)
          TextButton(
            onPressed: onViewAllPressed,
            style: TextButton.styleFrom(
              foregroundColor: GalacticColors.textWhiteAlpha50,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              viewAllText,
              style: GalacticTypography.bodySmall.copyWith(
                decoration: TextDecoration.underline,
                decorationColor: GalacticColors.textWhiteAlpha50,
              ),
            ),
          )
              .animate()
              .fadeIn(
                duration: GalacticTransitions.transitionNormal,
                curve: GalacticTransitions.cubicOut,
                delay: 200.ms,
              )
              .slideX(begin: 0.3, end: 0),
      ],
    );
  }
}