import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';
import '../../theme/clip_paths.dart';

/// Gradient Tag - matches CSS .card-tag, .upcoming-card .card-tag
/// Features: Clip-path-3 (bottom-right cut), gradient background, glow
class GradientTag extends StatelessWidget {
  final String text;
  final int gradientIndex; // 1-10
  final int clipPathIndex; // 1-9
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final TextStyle? style;
  final bool showGlow;

  const GradientTag({
    super.key,
    required this.text,
    this.gradientIndex = 1,
    this.clipPathIndex = 3,
    this.width,
    this.height,
    this.padding,
    this.style,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (gradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];
    final clipper = getClipperByIndex(clipPathIndex);

    return ClipPath(
      clipper: clipper,
      child: Container(
        width: width,
        height: height,
        padding: padding ??
            const EdgeInsets.symmetric(
              horizontal: GalacticSpacing.md,
              vertical: GalacticSpacing.xs,
            ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: gradient,
          boxShadow: showGlow
              ? [
                  BoxShadow(
                    color: gradient.colors.first.withOpacity(0.5),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Text(
          text.toUpperCase(),
          style: style ??
              GalacticTypography.cardTag.copyWith(
                color: GalacticColors.pureWhite,
              ),
          textAlign: TextAlign.center,
        ),
      ),
    )
        .animate()
        .fadeIn(
          duration: GalacticTransitions.transitionFast,
          curve: GalacticTransitions.cubicOut,
        )
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1, 1),
          duration: GalacticTransitions.transitionNormal,
          curve: GalacticTransitions.cubicOut,
        );
  }
}

/// Animated Gradient Underline - matches CSS .section-title::after
/// Expands from center on appear
class GradientUnderline extends StatelessWidget {
  final int gradientIndex;
  final double width;
  final double height;
  final Duration duration;
  final Curve curve;
  final double delay;

  const GradientUnderline({
    super.key,
    this.gradientIndex = 1,
    this.width = 80,
    this.height = 4,
    this.duration = GalacticTransitions.transitionSlow,
    this.curve = GalacticTransitions.cubicOut,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (gradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    )
        .animate(delay: Duration(milliseconds: delay.toInt()))
        .scaleX(
          duration: duration,
          curve: curve,
        );
  }
}

/// Tournament Format Badge - matches tournament format tags
class TournamentFormatBadge extends StatelessWidget {
  final String format; // 'single_elim', 'double_elim', 'swiss', 'round_robin'
  final int gradientIndex;
  final bool isCompact;

  const TournamentFormatBadge({
    super.key,
    required this.format,
    this.gradientIndex = 1,
    this.isCompact = false,
  });

  String get _displayText {
    switch (format) {
      case 'single_elim':
        return 'SINGLE ELIM';
      case 'double_elim':
        return 'DOUBLE ELIM';
      case 'swiss':
        return 'SWISS';
      case 'round_robin':
        return 'ROUND ROBIN';
      default:
        return format.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientTag(
      text: _displayText,
      gradientIndex: gradientIndex,
      clipPathIndex: 3,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? GalacticSpacing.sm : GalacticSpacing.md,
        vertical: isCompact ? GalacticSpacing.xs : GalacticSpacing.xs,
      ),
      style: isCompact
          ? GalacticTypography.caption.copyWith(
              color: GalacticColors.pureWhite,
              fontWeight: FontWeight.w700,
            )
          : null,
    );
  }
}

/// Status Badge for matches/tournaments
class StatusBadge extends StatelessWidget {
  final String status;
  final int gradientIndex;

  const StatusBadge({
    super.key,
    required this.status,
    this.gradientIndex = 1,
  });

  String get _displayText {
    switch (status.toLowerCase()) {
      case 'upcoming':
        return 'UPCOMING';
      case 'live':
        return 'LIVE';
      case 'completed':
        return 'COMPLETED';
      case 'registration':
        return 'REGISTRATION';
      case 'cancelled':
        return 'CANCELLED';
      default:
        return status.toUpperCase();
    }
  }

  int get _defaultGradientIndex {
    switch (status.toLowerCase()) {
      case 'live':
        return 4; // Red/orange gradient
      case 'completed':
        return 5; // Green gradient
      case 'upcoming':
        return 1; // Purple gradient
      case 'registration':
        return 3; // Blue gradient
      default:
        return gradientIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientTag(
      text: _displayText,
      gradientIndex: _defaultGradientIndex,
      clipPathIndex: 3,
      padding: const EdgeInsets.symmetric(
        horizontal: GalacticSpacing.md,
        vertical: GalacticSpacing.xs,
      ),
    );
  }
}