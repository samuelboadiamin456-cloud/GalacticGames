import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';
import '../../theme/clip_paths.dart';

/// Galactic Card - matches CSS .news-card, .upcoming-card
/// Features: Oxford blue background, gradient tag with clip-path, hover effects
class GalacticCard extends StatelessWidget {
  final Widget child;
  final String? tag;
  final int tagGradientIndex; // 1-10
  final int clipPathIndex; // 1-9 for card shape
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final bool showBorder;
  final Color? borderColor;

  const GalacticCard({
    super.key,
    required this.child,
    this.tag,
    this.tagGradientIndex = 1,
    this.clipPathIndex = 1,
    this.onTap,
    this.padding,
    this.height,
    this.showBorder = true,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final clipper = getClipperByIndex(clipPathIndex);
    final gradient = GalacticButton._gradients[
        (tagGradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    final card = ClipPath(
      clipper: clipper,
      child: Container(
        height: height,
        padding: padding ?? const EdgeInsets.all(GalacticSpacing.lg),
        decoration: BoxDecoration(
          color: GalacticColors.bgDarkPurple,
          border: showBorder
              ? Border.all(
                  color: borderColor ?? GalacticColors.borderPurpleAlpha50,
                  width: 1,
                )
              : null,
          boxShadow: [
            GalacticShadows.shadowCard,
          ],
        ),
        child: child,
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: card
            .animate(target: onTap != null ? 1 : 0)
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.02, 1.02),
              duration: GalacticTransitions.transitionFast,
              curve: GalacticTransitions.cubicOut,
            )
            .then()
            .scale(
              begin: const Offset(1.02, 1.02),
              end: const Offset(1, 1),
              duration: GalacticTransitions.transitionFast,
              curve: GalacticTransitions.cubicOut,
            ),
      );
    }

    return card;
  }
}

/// Card with gradient tag (matches .card-tag from CSS)
class TaggedCard extends StatelessWidget {
  final Widget child;
  final String tag;
  final int tagGradientIndex;
  final int clipPathIndex;
  final double tagWidth;
  final double tagHeight;
  final EdgeInsetsGeometry? childPadding;

  const TaggedCard({
    super.key,
    required this.child,
    required this.tag,
    this.tagGradientIndex = 1,
    this.clipPathIndex = 3, // clip-path-3 for tag (bottom-right cut)
    this.tagWidth = 120,
    this.tagHeight = 32,
    this.childPadding,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (tagGradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];
    final clipper = getClipperByIndex(clipPathIndex);

    return GalacticCard(
      clipPathIndex: 1, // Base card uses rectangle
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Card content
          Padding(
            padding: childPadding ?? const EdgeInsets.all(GalacticSpacing.lg),
            child: child,
          ),
          // Gradient tag at top-right
          Positioned(
            top: GalacticSpacing.md,
            right: GalacticSpacing.md,
            child: ClipPath(
              clipper: clipper,
              child: Container(
                width: tagWidth,
                height: tagHeight,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: gradient,
                  boxShadow: [
                    GalacticShadows.glowPurple,
                  ],
                ),
                child: Text(
                  tag.toUpperCase(),
                  style: GalacticTypography.cardTag,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tournament card (matches .upcoming-card from CSS)
class TournamentCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String date;
  final String prize;
  final String gameIcon;
  final String tag;
  final int tagGradientIndex;
  final VoidCallback? onTap;
  final bool isLeft; // For clip-path variants (left/right cards)

  const TournamentCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.prize,
    required this.gameIcon,
    required this.tag,
    this.tagGradientIndex = 1,
    this.onTap,
    this.isLeft = true,
  });

  @override
  Widget build(BuildContext context) {
    final clipPathIndex = isLeft ? 2 : 4; // clip-path-2 (left) or clip-path-4 (right)
    final gradient = GalacticButton._gradients[
        (tagGradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return GalacticCard(
      clipPathIndex: clipPathIndex,
      onTap: onTap,
      padding: const EdgeInsets.all(GalacticSpacing.lg),
      child: Row(
        children: [
          // Game icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: GalacticRadii.radius12,
              boxShadow: [
                GalacticShadows.glowPurple,
              ],
            ),
            child: Center(
              child: Text(
                gameIcon,
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
          const SizedBox(width: GalacticSpacing.lg),
          // Tournament info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GalacticTypography.titleLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: GalacticSpacing.xs),
                Text(
                  subtitle,
                  style: GalacticTypography.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: GalacticSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: GalacticColors.textWhiteAlpha50,
                    ),
                    const SizedBox(width: GalacticSpacing.xs),
                    Text(
                      date,
                      style: GalacticTypography.bodySmall,
                    ),
                    const SizedBox(width: GalacticSpacing.md),
                    Icon(
                      Icons.monetization_on,
                      size: 14,
                      color: GalacticColors.gradientYellow1,
                    ),
                    const SizedBox(width: GalacticSpacing.xs),
                    Text(
                      prize,
                      style: GalacticTypography.bodySmall.copyWith(
                        color: GalacticColors.gradientYellow1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Tag
          ClipPath(
            clipper: ClipPath3(),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: GalacticSpacing.md,
                vertical: GalacticSpacing.xs,
              ),
              decoration: BoxDecoration(
                gradient: gradient,
              ),
              child: Text(
                tag.toUpperCase(),
                style: GalacticTypography.cardTag,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// News card (matches .news-card from CSS)
class NewsCard extends StatelessWidget {
  final String imageUrl;
  final String category;
  final String title;
  final String excerpt;
  final String date;
  final int categoryGradientIndex;
  final VoidCallback? onTap;

  const NewsCard({
    super.key,
    required this.imageUrl,
    required this.category,
    required this.title,
    required this.excerpt,
    required this.date,
    this.categoryGradientIndex = 1,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (categoryGradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return GalacticCard(
      clipPathIndex: 1,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image with category tag overlay
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.network(
                  imageUrl,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        gradient: gradient,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: GalacticColors.textWhiteAlpha50,
                          size: 48,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Category tag
              Positioned(
                top: GalacticSpacing.md,
                left: GalacticSpacing.md,
                child: ClipPath(
                  clipper: ClipPath3(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: GalacticSpacing.md,
                      vertical: GalacticSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      gradient: gradient,
                    ),
                    child: Text(
                      category.toUpperCase(),
                      style: GalacticTypography.cardTag,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(GalacticSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GalacticTypography.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: GalacticSpacing.sm),
                Text(
                  excerpt,
                  style: GalacticTypography.bodySmall,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: GalacticSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: GalacticColors.textWhiteAlpha50,
                    ),
                    const SizedBox(width: GalacticSpacing.xs),
                    Text(
                      date,
                      style: GalacticTypography.bodySmall,
                    ),
                    const Spacer(),
                    GalacticButtonSmall(
                      text: 'Read More',
                      onPressed: onTap,
                      isOutlined: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}