import 'package:flutter/material.dart';

/// Custom ClipPath implementations for the 9 clip-path geometries from CSS
/// Each corresponds to --clip-path-1 through --clip-path-9 in assets/css/style.css

/// Rectangle - standard rectangular clip
class ClipPath1 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Bottom-left cut corner (30px)
class ClipPath2 extends CustomClipper<Path> {
  static const double cutSize = 30.0;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height - cutSize)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Bottom-right cut corner (30px)
class ClipPath3 extends CustomClipper<Path> {
  static const double cutSize = 30.0;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - cutSize, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Top-left cut corner (30px)
class ClipPath4 extends CustomClipper<Path> {
  static const double cutSize = 30.0;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(cutSize, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Bottom-left cut corner (30px) - alternate orientation
class ClipPath5 extends CustomClipper<Path> {
  static const double cutSize = 30.0;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height - cutSize)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Bottom-right cut corner (30px) - alternate orientation
class ClipPath6 extends CustomClipper<Path> {
  static const double cutSize = 30.0;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(cutSize, size.height)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Top-left cut corner (30px) - alternate orientation
class ClipPath7 extends CustomClipper<Path> {
  static const double cutSize = 30.0;

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(cutSize, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Circle clip (50% radius at center) - for social links
class ClipPath8 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final radius = size.shortestSide / 2;
    final center = Offset(size.width / 2, size.height / 2);
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Rectangle (same as clip-path-1) - for general use
class ClipPath9 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Factory to get clipper by index (1-9)
CustomClipper<Path> getClipperByIndex(int index) {
  switch (index) {
    case 1:
      return ClipPath1();
    case 2:
      return ClipPath2();
    case 3:
      return ClipPath3();
    case 4:
      return ClipPath4();
    case 5:
      return ClipPath5();
    case 6:
      return ClipPath6();
    case 7:
      return ClipPath7();
    case 8:
      return ClipPath8();
    case 9:
      return ClipPath9();
    default:
      return ClipPath1();
  }
}

/// Animated clip-path for button hover ripple effect
/// Matches CSS: --top and --left CSS variables for ripple position
class RippleClipPath extends CustomClipper<Path> {
  final double progress;
  final Offset center;

  RippleClipPath({required this.progress, required this.center});

  @override
  Path getClip(Size size) {
    final radius = size.longestSide * progress;
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return oldClipper is RippleClipPath &&
        (oldClipper.progress != progress || oldClipper.center != center);
  }
}

/// Navbar mobile slide-down clip-path
/// Matches CSS: clip-path: polygon(0 0, 100% 0, 100% 100%, 0 100%) with height animation
class NavbarSlideClipPath extends CustomClipper<Path> {
  final double heightProgress; // 0.0 to 1.0

  NavbarSlideClipPath({required this.heightProgress});

  @override
  Path getClip(Size size) {
    final height = size.height * heightProgress;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, height)
      ..lineTo(0, height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return oldClipper is NavbarSlideClipPath && oldClipper.heightProgress != heightProgress;
  }
}