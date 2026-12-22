import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/design_tokens.dart';
import '../../theme/clip_paths.dart';

/// Galactic Button - matches CSS .btn exactly
/// Features: gradient background, clip-path-3 shape, ripple hover effect, glow shadows
class GalacticButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final double? width;
  final double height;
  final int gradientIndex; // 1-10 for different gradients

  const GalacticButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.width,
    this.height = 48,
    this.gradientIndex = 1,
  });

  @override
  State<GalacticButton> createState() => _GalacticButtonState();
}

class _GalacticButtonState extends State<GalacticButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _rippleController;
  Offset? _rippleCenter;
  bool _isHovered = false;
  bool _isPressed = false;

  static final List<LinearGradient> _gradients = [
    GalacticGradients.gradient1,
    GalacticGradients.gradient2,
    GalacticGradients.gradient3,
    GalacticGradients.gradient4,
    GalacticGradients.gradient5,
    GalacticGradients.gradient6,
    GalacticGradients.gradient7,
    GalacticGradients.gradient8,
    GalacticGradients.gradient9,
    GalacticGradients.gradient10,
  ];

  LinearGradient get _currentGradient =>
      _gradients[(widget.gradientIndex - 1).clamp(0, _gradients.length - 1)];

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      duration: GalacticTransitions.transitionNormal,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() {
      _rippleCenter = details.localPosition;
      _isPressed = true;
    });
    _rippleController.forward(from: 0);
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() {
      _isPressed = false;
    });
  }

  void _handleTapCancel() {
    setState(() {
      _isPressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;
    final gradient = _currentGradient;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: GalacticTransitions.transitionFast,
          curve: GalacticTransitions.cubicOut,
          width: widget.width,
          height: widget.height,
          transform: Matrix4.identity()
            ..scale(_isPressed ? 0.98 : (_isHovered && !isDisabled ? 1.02 : 1.0)),
          child: ClipPath(
            clipper: ClipPath3(),
            child: Stack(
              children: [
                // Base gradient background
                Container(
                  decoration: BoxDecoration(
                    gradient: isDisabled
                        ? LinearGradient(
                            colors: [
                              gradient.colors[0].withValues(alpha: 0.5),
                              gradient.colors[1].withValues(alpha: 0.5),
                            ],
                          )
                        : gradient,
                    boxShadow: !isDisabled && (_isHovered || _isPressed)
                        ? [
                            GalacticShadows.shadowButtonHover,
                            GalacticShadows.glowPurple,
                          ]
                        : [
                            GalacticShadows.shadowButton,
                          ],
                  ),
                ),

                // Ripple effect
                if (_rippleCenter != null && !isDisabled)
                  AnimatedBuilder(
                    animation: _rippleController,
                    builder: (context, child) {
                      return ClipPath(
                        clipper: RippleClipPath(
                          progress: _rippleController.value,
                          center: _rippleCenter!,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: GalacticColors.textWhite
                                .withValues(alpha: 0.3 * (1 - _rippleController.value)),
                          ),
                        ),
                      );
                    },
                  ),

                // Content
                Center(
                  child: widget.isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              GalacticColors.textWhite,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(
                                widget.icon,
                                size: 18,
                                color: GalacticColors.textWhite,
                              ),
                              const SizedBox(width: GalacticSpacing.sm),
                            ],
                            Text(
                              widget.text,
                              style: GalacticTypography.btnText.copyWith(
                                color: isDisabled
                                    ? GalacticColors.textWhiteAlpha50
                                    : GalacticColors.textWhite,
                              ),
                            ),
                          ],
                        ).animate(
                          effects: [
                            FadeEffect(
                              duration: GalacticTransitions.transitionFast,
                              curve: GalacticTransitions.cubicOut,
                            ),
                          ],
                        ),
                ),

                // Outline variant border
                if (widget.isOutlined)
                  Positioned.fill(
                    child: ClipPath(
                      clipper: ClipPath3(),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isDisabled
                                ? GalacticColors.borderPurpleAlpha50
                                : GalacticColors.borderPurple,
                            width: 1.5,
                          ),
                          gradient: null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small variant for secondary actions
class GalacticButtonSmall extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isOutlined;

  const GalacticButtonSmall({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return GalacticButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isOutlined: isOutlined,
      height: 36,
    );
  }
}

/// Icon-only button (for social links, etc.)
class GalacticIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final int gradientIndex;

  const GalacticIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 44,
    this.gradientIndex = 1,
  });

  @override
  State<GalacticIconButton> createState() => _GalacticIconButtonState();
}

class _GalacticIconButtonState extends State<GalacticIconButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: GalacticTransitions.transitionFast,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null;
    final gradient = GalacticButton._gradients[
        (widget.gradientIndex - 1).clamp(0, GalacticButton._gradients.length - 1)];

    return MouseRegion(
      onEnter: (_) {
        if (!isDisabled) {
          setState(() => _isHovered = true);
          _scaleController.forward();
        }
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _scaleController.reverse();
      },
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedBuilder(
          animation: _scaleController,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 + (_scaleController.value * 0.1),
              child: ClipPath(
                clipper: ClipPath8(),
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    gradient: isDisabled
                        ? LinearGradient(
                            colors: [
                              gradient.colors[0].withValues(alpha: 0.5),
                              gradient.colors[1].withValues(alpha: 0.5),
                            ],
                          )
                        : gradient,
                    boxShadow: !isDisabled && _isHovered
                        ? [
                            GalacticShadows.shadowButtonHover,
                            GalacticShadows.glowPurple,
                          ]
                        : [
                            GalacticShadows.shadowButton,
                          ],
                  ),
                  child: Icon(
                    widget.icon,
                    color: isDisabled
                        ? GalacticColors.textWhiteAlpha50
                        : GalacticColors.textWhite,
                    size: widget.size * 0.5,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}