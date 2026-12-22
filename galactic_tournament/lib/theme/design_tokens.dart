import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Galactic Squad Design Tokens
/// Mapped from CSS custom properties in assets/css/style.css
/// All colors, gradients, typography, spacing, shadows, radii, and transitions preserved exactly.

class GalacticColors {
  // Background colors (dark theme default)
  static const Color bgPurple = Color(0xFF1E1B3A);
  static const Color bgDarkPurple = Color(0xFF15132A);
  static const Color bgOxfordBlue = Color(0xFF0C0A1A);
  static const Color bgJet = Color(0xFF0A0A0A);
  static const Color bgDarkPurpleAlpha80 = Color(0xCC15132A); // 80% opacity

  // Gradient colors
  static const Color gradientPurple1 = Color(0xFF6C4EF5);
  static const Color gradientPurple2 = Color(0xFF9B6BFF);
  static const Color gradientPink1 = Color(0xFFE85DB3);
  static const Color gradientPink2 = Color(0xFFFF7FCF);
  static const Color gradientBlue1 = Color(0xFF4FD1FF);
  static const Color gradientBlue2 = Color(0xFF6C4EF5);
  static const Color gradientCyan1 = Color(0xFF00F5FF);
  static const Color gradientCyan2 = Color(0xFF4FD1FF);
  static const Color gradientGreen1 = Color(0xFF4EFF9E);
  static const Color gradientGreen2 = Color(0xFF00F5A0);
  static const Color gradientYellow1 = Color(0xFFFFD700);
  static const Color gradientYellow2 = Color(0xFFFFB800);
  static const Color gradientRed1 = Color(0xFFFF4757);
  static const Color gradientRed2 = Color(0xFFFF6B6B);

  // Text colors
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textWhiteAlpha70 = Color(0xB3FFFFFF);
  static const Color textWhiteAlpha50 = Color(0x80FFFFFF);
  static const Color textPurpleLight = Color(0xFFB8A8FF);
  static const Color textPurple = Color(0xFF9B6BFF);
  static const Color textPink = Color(0xFFFF7FCF);
  static const Color textCyan = Color(0xFF4FD1FF);

  // Border colors
  static const Color borderPurple = Color(0xFF3A2E6B);
  static const Color borderPurpleAlpha50 = Color(0x803A2E6B);
  static const Color borderGradient = Color(0xFF6C4EF5);

  // Semantic colors
  static const Color success = Color(0xFF4EFF9E);
  static const Color warning = Color(0xFFFFD700);
  static const Color error = Color(0xFFFF4757);
  static const Color info = Color(0xFF4FD1FF);

  // Shadow colors
  static const Color shadowColor = Color(0x33000000); // 20% black
  static const Color shadowColorStrong = Color(0x66000000); // 40% black
  static const Color glowPurple = Color(0x4D6C4EF5); // 30% purple
  static const Color glowPink = Color(0x4DE85DB3); // 30% pink
  static const Color glowCyan = Color(0x4D4FD1FF); // 30% cyan
}

class GalacticGradients {
  // Primary gradients from CSS
  static const LinearGradient gradient1 = LinearGradient(
    colors: [GalacticColors.gradientPurple1, GalacticColors.gradientPurple2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient2 = LinearGradient(
    colors: [GalacticColors.gradientPink1, GalacticColors.gradientPink2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient3 = LinearGradient(
    colors: [GalacticColors.gradientBlue1, GalacticColors.gradientBlue2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient4 = LinearGradient(
    colors: [GalacticColors.gradientCyan1, GalacticColors.gradientCyan2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient5 = LinearGradient(
    colors: [GalacticColors.gradientGreen1, GalacticColors.gradientGreen2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient6 = LinearGradient(
    colors: [GalacticColors.gradientYellow1, GalacticColors.gradientYellow2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient7 = LinearGradient(
    colors: [GalacticColors.gradientRed1, GalacticColors.gradientRed2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient8 = LinearGradient(
    colors: [GalacticColors.gradientPurple1, GalacticColors.gradientPink1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient9 = LinearGradient(
    colors: [GalacticColors.gradientBlue1, GalacticColors.gradientPurple1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient gradient10 = LinearGradient(
    colors: [GalacticColors.gradientCyan1, GalacticColors.gradientGreen1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Overlay gradients (from slide/style1.css)
  static const LinearGradient overlayGradient = LinearGradient(
    colors: [GalacticColors.gradientPurple1, GalacticColors.gradientPink1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Hero background gradient
  static const LinearGradient heroGradient = LinearGradient(
    colors: [
      GalacticColors.bgOxfordBlue,
      GalacticColors.bgDarkPurple,
      GalacticColors.bgPurple,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.5, 1.0],
  );

  // Card tag gradient
  static const LinearGradient cardTagGradient = LinearGradient(
    colors: [GalacticColors.gradientPurple1, GalacticColors.gradientPurple2],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Button gradient
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [GalacticColors.gradientPurple1, GalacticColors.gradientPurple2],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Social link gradient
  static const LinearGradient socialGradient = LinearGradient(
    colors: [GalacticColors.gradientPurple1, GalacticColors.gradientPurple2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class GalacticTypography {
  // Font families
  static const String fontFamilyOxanium = 'Oxanium';
  static const String fontFamilyWorkSans = 'Work Sans';

  // Font sizes (from CSS --fontSize-1 through --fontSize-8)
  static const double fontSize1 = 4.5; // 4.5rem = 72px - Display largest
  static const double fontSize2 = 3.5; // 3.5rem = 56px - Display large
  static const double fontSize3 = 2.5; // 2.5rem = 40px - Display medium
  static const double fontSize4 = 2.0; // 2rem = 32px - Display small / H1
  static const double fontSize5 = 1.5; // 1.5rem = 24px - H2 / Title large
  static const double fontSize6 = 1.25; // 1.25rem = 20px - H3 / Title medium
  static const double fontSize7 = 1.0; // 1rem = 16px - Body large / Base
  static const double fontSize8 = 0.875; // 0.875rem = 14px - Body small / Label

  // Font weights
  static const FontWeight weightRegular = FontWeight.w400;
  static const FontWeight weightMedium = FontWeight.w500;
  static const FontWeight weightSemiBold = FontWeight.w600;
  static const FontWeight weightBold = FontWeight.w700;
  static const FontWeight weightExtraBold = FontWeight.w800;

  // Line heights
  static const double lineHeightTight = 1.1;
  static const double lineHeightNormal = 1.5;
  static const double lineHeightRelaxed = 1.7;

  // Letter spacing
  static const double letterSpacingTight = -0.5;
  static const double letterSpacingNormal = 0;
  static const double letterSpacingWide = 0.5;
  static const double letterSpacingWider = 1.0;
  static const double letterSpacingUppercase = 2.0;

  // Text styles using Google Fonts
  static TextStyle get displayLarge => GoogleFonts.oxanium(
    fontSize: fontSize1,
    fontWeight: weightBold,
    color: GalacticColors.textWhite,
    height: lineHeightTight,
    letterSpacing: letterSpacingTight,
  );

  static TextStyle get displayMedium => GoogleFonts.oxanium(
    fontSize: fontSize2,
    fontWeight: weightBold,
    color: GalacticColors.textWhite,
    height: lineHeightTight,
    letterSpacing: letterSpacingTight,
  );

  static TextStyle get displaySmall => GoogleFonts.oxanium(
    fontSize: fontSize3,
    fontWeight: weightBold,
    color: GalacticColors.textWhite,
    height: lineHeightTight,
    letterSpacing: letterSpacingTight,
  );

  static TextStyle get headlineLarge => GoogleFonts.oxanium(
    fontSize: fontSize4,
    fontWeight: weightBold,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get headlineMedium => GoogleFonts.oxanium(
    fontSize: fontSize5,
    fontWeight: weightSemiBold,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get headlineSmall => GoogleFonts.oxanium(
    fontSize: fontSize6,
    fontWeight: weightSemiBold,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get titleLarge => GoogleFonts.workSans(
    fontSize: fontSize5,
    fontWeight: weightSemiBold,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get titleMedium => GoogleFonts.workSans(
    fontSize: fontSize6,
    fontWeight: weightMedium,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get titleSmall => GoogleFonts.workSans(
    fontSize: fontSize7,
    fontWeight: weightMedium,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get bodyLarge => GoogleFonts.workSans(
    fontSize: fontSize7,
    fontWeight: weightRegular,
    color: GalacticColors.textWhiteAlpha70,
    height: lineHeightRelaxed,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get bodyMedium => GoogleFonts.workSans(
    fontSize: fontSize8,
    fontWeight: weightRegular,
    color: GalacticColors.textWhiteAlpha70,
    height: lineHeightRelaxed,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get bodySmall => GoogleFonts.workSans(
    fontSize: 12,
    fontWeight: weightRegular,
    color: GalacticColors.textWhiteAlpha50,
    height: lineHeightNormal,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get labelLarge => GoogleFonts.oxanium(
    fontSize: fontSize8,
    fontWeight: weightSemiBold,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingUppercase,
  );

  static TextStyle get labelMedium => GoogleFonts.oxanium(
    fontSize: 12,
    fontWeight: weightSemiBold,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingUppercase,
  );

  static TextStyle get labelSmall => GoogleFonts.oxanium(
    fontSize: 10,
    fontWeight: weightSemiBold,
    color: GalacticColors.textWhiteAlpha70,
    height: lineHeightNormal,
    letterSpacing: letterSpacingUppercase,
  );

  // Special styles matching CSS classes
  static TextStyle get sectionSubtitle => GoogleFonts.oxanium(
    fontSize: 14,
    fontWeight: weightSemiBold,
    color: GalacticColors.textPurple,
    height: 1.0,
    letterSpacing: letterSpacingWider,
  );

  static TextStyle get sectionTitle => GoogleFonts.oxanium(
    fontSize: 40,
    fontWeight: weightBold,
    color: GalacticColors.textWhite,
    height: lineHeightTight,
    letterSpacing: letterSpacingTight,
  );

  static TextStyle get h1 => GoogleFonts.oxanium(
    fontSize: 48,
    fontWeight: weightBold,
    color: GalacticColors.textWhite,
    height: lineHeightTight,
    letterSpacing: letterSpacingTight,
  );

  static TextStyle get h2 => GoogleFonts.oxanium(
    fontSize: 36,
    fontWeight: weightBold,
    color: GalacticColors.textWhite,
    height: lineHeightTight,
    letterSpacing: letterSpacingTight,
  );

  static TextStyle get h3 => GoogleFonts.oxanium(
    fontSize: 28,
    fontWeight: weightSemiBold,
    color: GalacticColors.textWhite,
    height: lineHeightNormal,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get btnText => GoogleFonts.oxanium(
    fontSize: 14,
    fontWeight: weightSemiBold,
    color: GalacticColors.textWhite,
    height: 1.0,
    letterSpacing: letterSpacingUppercase,
  );

  static TextStyle get cardTag => GoogleFonts.oxanium(
    fontSize: 12,
    fontWeight: weightBold,
    color: GalacticColors.textWhite,
    height: 1.0,
    letterSpacing: letterSpacingUppercase,
  );

  static TextStyle get navLink => GoogleFonts.workSans(
    fontSize: 14,
    fontWeight: weightMedium,
    color: GalacticColors.textWhiteAlpha70,
    height: 1.0,
    letterSpacing: letterSpacingNormal,
  );

  static TextStyle get footerText => GoogleFonts.workSans(
    fontSize: 14,
    fontWeight: weightRegular,
    color: GalacticColors.textWhiteAlpha50,
    height: lineHeightRelaxed,
    letterSpacing: letterSpacingNormal,
  );
}

class GalacticSpacing {
  // Section spacing (from CSS --section-spacing = 80px)
  static const double sectionSpacing = 80.0;
  static const double sectionSpacingMobile = 60.0;

  // Container padding
  static const double containerPaddingHorizontal = 24.0;
  static const double containerPaddingHorizontalDesktop = 120.0;

  // Component spacing
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  // Grid gaps
  static const double gridGapMobile = 16.0;
  static const double gridGapTablet = 24.0;
  static const double gridGapDesktop = 32.0;
}

class GalacticShadows {
  // Base shadows (from CSS --shadow = 0 10px 40px rgba(0,0,0,0.3))
  static const BoxShadow shadowBase = BoxShadow(
    color: GalacticColors.shadowColor,
    offset: Offset(0, 10),
    blurRadius: 40,
    spreadRadius: 0,
  );

  static const BoxShadow shadowCard = BoxShadow(
    color: GalacticColors.shadowColorStrong,
    offset: Offset(0, 20),
    blurRadius: 50,
    spreadRadius: 0,
  );

  static const BoxShadow shadowButton = BoxShadow(
    color: GalacticColors.glowPurple,
    offset: Offset(0, 8),
    blurRadius: 25,
    spreadRadius: 0,
  );

  static const BoxShadow shadowButtonHover = BoxShadow(
    color: GalacticColors.glowPurple,
    offset: Offset(0, 12),
    blurRadius: 35,
    spreadRadius: 5,
  );

  static const BoxShadow shadowInput = BoxShadow(
    color: GalacticColors.shadowColor,
    offset: Offset(0, 4),
    blurRadius: 15,
    spreadRadius: 0,
  );

  static const BoxShadow shadowOverlay = BoxShadow(
    color: GalacticColors.shadowColorStrong,
    offset: Offset(0, 30),
    blurRadius: 60,
    spreadRadius: 0,
  );

  // Glow shadows for interactive elements
  static const BoxShadow glowPurple = BoxShadow(
    color: GalacticColors.glowPurple,
    offset: Offset(0, 0),
    blurRadius: 20,
    spreadRadius: 5,
  );

  static const BoxShadow glowPink = BoxShadow(
    color: GalacticColors.glowPink,
    offset: Offset(0, 0),
    blurRadius: 20,
    spreadRadius: 5,
  );

  static const BoxShadow glowCyan = BoxShadow(
    color: GalacticColors.glowCyan,
    offset: Offset(0, 0),
    blurRadius: 20,
    spreadRadius: 5,
  );
}

class GalacticRadii {
  // Border radii (from CSS --radius-circle, --radius-5, --radius-3)
  static const BorderRadius radiusCircle = BorderRadius.all(Radius.circular(9999));
  static const BorderRadius radius5 = BorderRadius.all(Radius.circular(5));
  static const BorderRadius radius3 = BorderRadius.all(Radius.circular(3));
  static const BorderRadius radius8 = BorderRadius.all(Radius.circular(8));
  static const BorderRadius radius12 = BorderRadius.all(Radius.circular(12));
  static const BorderRadius radius16 = BorderRadius.all(Radius.circular(16));
  static const BorderRadius radius24 = BorderRadius.all(Radius.circular(24));

  // Asymmetric radii for cards
  static const BorderRadius radiusCardTop = BorderRadius.vertical(top: Radius.circular(16));
  static const BorderRadius radiusCardBottom = BorderRadius.vertical(bottom: Radius.circular(16));
}

class GalacticTransitions {
  // Transition durations (from CSS --transition-1, --transition-2)
  static const Duration transitionFast = Duration(milliseconds: 150); // --transition-2
  static const Duration transitionNormal = Duration(milliseconds: 250); // --transition-1
  static const Duration transitionSlow = Duration(milliseconds: 350);

  // Curves (from CSS --cubic-out = cubic-bezier(0.33, 0.85, 0.4, 0.96))
  static const Cubic cubicOut = Cubic(0.33, 0.85, 0.4, 0.96);
  static const Cubic cubicInOut = Cubic(0.65, 0, 0.35, 1);
  static const Cubic easeOut = Curves.easeOut;
  static const Cubic easeInOut = Curves.easeInOut;
}

class GalacticBreakpoints {
  // Media query breakpoints matching CSS exactly
  static const double mobile = 575;
  static const double tablet = 768;
  static const double desktop = 992;
  static const double largeDesktop = 1200;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobile;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobile &&
      MediaQuery.of(context).size.width < desktop;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktop;

  static bool isLargeDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= largeDesktop;
}

class GalacticZIndex {
  static const int cursor = 9999;
  static const int backToTop = 1000;
  static const int navbar = 100;
  static const int modal = 200;
  static const int toast = 300;
  static const int tooltip = 400;
}

class GalacticClipPaths {
  // SVG path strings for the 9 clip-paths from CSS
  // These are used by CustomClipper classes in clip_paths.dart

  // --clip-path-1: polygon(0 0, 100% 0, 100% 100%, 0 100%)
  static const String clipPath1 = 'polygon(0 0, 100% 0, 100% 100%, 0 100%)';

  // --clip-path-2: polygon(0 0, 100% 0, 100% 100%, 0 calc(100% - 30px))
  static const String clipPath2 = 'polygon(0 0, 100% 0, 100% 100%, 0 calc(100% - 30px))';

  // --clip-path-3: polygon(0 0, 100% 0, calc(100% - 30px) 100%, 0 100%)
  static const String clipPath3 = 'polygon(0 0, 100% 0, calc(100% - 30px) 100%, 0 100%)';

  // --clip-path-4: polygon(30px 0, 100% 0, 100% 100%, 0 100%)
  static const String clipPath4 = 'polygon(30px 0, 100% 0, 100% 100%, 0 100%)';

  // --clip-path-5: polygon(0 0, 100% 0, 100% 100%, 0 calc(100% - 30px))
  static const String clipPath5 = 'polygon(0 0, 100% 0, 100% 100%, 0 calc(100% - 30px))';

  // --clip-path-6: polygon(0 0, 100% 0, 100% 100%, 30px 100%)
  static const String clipPath6 = 'polygon(0 0, 100% 0, 100% 100%, 30px 100%)';

  // --clip-path-7: polygon(30px 0, 100% 0, 100% 100%, 0 100%)
  static const String clipPath7 = 'polygon(30px 0, 100% 0, 100% 100%, 0 100%)';

  // --clip-path-8: polygon(0 0, 100% 0, 100% 100%, 0 100%) with circle(50% at 50% 50%)
  // Actually used as circle for social links
  static const String clipPath8 = 'circle(50% at 50% 50%)';

  // --clip-path-9: polygon(0 0, 100% 0, 100% 100%, 0 100%) - rectangle
  static const String clipPath9 = 'polygon(0 0, 100% 0, 100% 100%, 0 100%)';
}