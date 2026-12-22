import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';
import '../../theme/clip_paths.dart';

/// Games Grid - matches CSS .games-grid
/// Features: Gradient overlay on hover, category tag with clip-path-3, responsive grid
class GamesGrid extends StatelessWidget {
  final List<GameItem> games;
  final int crossAxisCount;
  final double childAspectRatio;
  final double spacing;
  final double runSpacing;

  const GamesGrid({
    super.key,
    required this.games,
    this.crossAxisCount = 4,
    this.childAspectRatio = 1.0,
    this.spacing = GalacticSpacing.lg,
    this.runSpacing = GalacticSpacing.lg,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: spacing,
        mainAxisSpacing: runSpacing,
      ),
      itemCount: games.length,
      itemBuilder: (context, index) {
        final game = games[index];
        return GameCard(game: game, index: index);
      },
    );
  }
}

/// Individual Game Card
class GameCard extends StatefulWidget {
  final GameItem game;
  final int index;

  const GameCard({
    super.key,
    required this.game,
    required this.index,
  });

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final gradient = GalacticButton._gradients[
        (widget.game.gradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.game.onTap,
        child: AnimatedContainer(
          duration: GalacticTransitions.transitionNormal,
          curve: GalacticTransitions.cubicOut,
          transform: Matrix4.identity()..translate(0.0, _isHovered ? -8.0 : 0.0),
          child: Stack(
            children: [
              // Game image with gradient overlay
              ClipRRect(
                borderRadius: GalacticRadii.radius12,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Game image
                    Image.network(
                      widget.game.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: gradient,
                          ),
                          child: Center(
                            child: Text(
                              widget.game.iconEmoji,
                              style: const TextStyle(fontSize: 64),
                            ),
                          ),
                        );
                      },
                    ),
                    // Gradient overlay (appears on hover)
                    AnimatedOpacity(
                      opacity: _isHovered ? 1 : 0,
                      duration: GalacticTransitions.transitionNormal,
                      curve: GalacticTransitions.cubicOut,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              gradient.colors.last.withOpacity(0.9),
                            ],
                          ),
                          borderRadius: GalacticRadii.radius12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Category tag (top-left)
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
                      widget.game.category.toUpperCase(),
                      style: GalacticTypography.cardTag,
                    ),
                  ),
                ),
              ),

              // Game info (bottom, visible on hover)
              AnimatedPositioned(
                duration: GalacticTransitions.transitionNormal,
                curve: GalacticTransitions.cubicOut,
                bottom: _isHovered ? GalacticSpacing.md : -100,
                left: GalacticSpacing.md,
                right: GalacticSpacing.md,
                child: Opacity(
                  opacity: _isHovered ? 1 : 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.game.title,
                        style: GalacticTypography.titleLarge.copyWith(
                          color: GalacticColors.pureWhite,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: GalacticSpacing.xs),
                      Text(
                        widget.game.description,
                        style: GalacticTypography.bodySmall.copyWith(
                          color: GalacticColors.textWhiteAlpha50,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(
          duration: GalacticTransitions.transitionNormal,
          curve: GalacticTransitions.cubicOut,
          delay: (100 * widget.index).ms,
        )
        .slideY(begin: 0.3, end: 0, delay: (100 * widget.index).ms);
  }
}

/// Game Item Data
class GameItem {
  final String id;
  final String title;
  final String category;
  final String description;
  final String imageUrl;
  final String iconEmoji;
  final int gradientIndex; // 1-10
  final VoidCallback? onTap;

  const GameItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.iconEmoji,
    this.gradientIndex = 1,
    this.onTap,
  });
}

/// Responsive Games Grid - adjusts columns based on screen width
class ResponsiveGamesGrid extends StatelessWidget {
  final List<GameItem> games;
  final double spacing;
  final double runSpacing;

  const ResponsiveGamesGrid({
    super.key,
    required this.games,
    this.spacing = GalacticSpacing.lg,
    this.runSpacing = GalacticSpacing.lg,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount;
        double childAspectRatio;

        if (constraints.maxWidth < 575) {
          crossAxisCount = 1;
          childAspectRatio = 2.5;
        } else if (constraints.maxWidth < 768) {
          crossAxisCount = 2;
          childAspectRatio = 1.3;
        } else if (constraints.maxWidth < 992) {
          crossAxisCount = 3;
          childAspectRatio = 1.1;
        } else if (constraints.maxWidth < 1200) {
          crossAxisCount = 4;
          childAspectRatio = 1.0;
        } else {
          crossAxisCount = 4;
          childAspectRatio = 1.0;
        }

        return GamesGrid(
          games: games,
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          spacing: spacing,
          runSpacing: runSpacing,
        );
      },
    );
  }
}