import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'design_tokens.dart';

/// Galactic Squad App Theme
/// Assembles complete ThemeData with dark theme as default
/// Matches all CSS design tokens exactly

class GalacticTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark();
    return base.copyWith(
      // Color scheme matching CSS exactly
      colorScheme: const ColorScheme.dark(
        primary: GalacticColors.gradientPurple1,
        secondary: GalacticColors.gradientPink1,
        tertiary: GalacticColors.gradientCyan1,
        surface: GalacticColors.bgDarkPurple,
        surfaceContainerHighest: GalacticColors.bgPurple,
        surfaceContainerHigh: GalacticColors.bgOxfordBlue,
        surfaceContainer: GalacticColors.bgDarkPurple,
        surfaceContainerLow: GalacticColors.bgPurple,
        surfaceContainerLowest: GalacticColors.bgOxfordBlue,
        onPrimary: GalacticColors.textWhite,
        onSecondary: GalacticColors.textWhite,
        onSurface: GalacticColors.textWhite,
        onSurfaceVariant: GalacticColors.textWhiteAlpha70,
        outline: GalacticColors.borderPurple,
        outlineVariant: GalacticColors.borderPurpleAlpha50,
        shadow: GalacticColors.shadowColor,
        scrim: GalacticColors.shadowColorStrong,
        inverseSurface: GalacticColors.textWhite,
        onInverseSurface: GalacticColors.bgJet,
        inversePrimary: GalacticColors.gradientPurple2,
        error: GalacticColors.error,
        onError: GalacticColors.textWhite,
      ),

      // Scaffold background
      scaffoldBackgroundColor: GalacticColors.bgOxfordBlue,

      // App bar theme
      appBarTheme: AppBarTheme(
        backgroundColor: GalacticColors.bgDarkPurpleAlpha80,
        foregroundColor: GalacticColors.textWhite,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GalacticTypography.headlineMedium,
        iconTheme: const IconThemeData(color: GalacticColors.textWhite),
        actionsIconTheme: const IconThemeData(color: GalacticColors.textWhite),
        toolbarHeight: 72,
        shape: const Border(
          bottom: BorderSide(
            color: GalacticColors.borderPurpleAlpha50,
            width: 1,
          ),
        ),
      ),

      // Card theme
      cardTheme: CardThemeData(
        color: GalacticColors.bgDarkPurple,
        elevation: 0,
        shadowColor: GalacticColors.shadowColorStrong,
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radius16,
          side: const BorderSide(
            color: GalacticColors.borderPurpleAlpha50,
            width: 1,
          ),
        ),
        margin: const EdgeInsets.all(GalacticSpacing.md),
      ),

      // Elevated button theme (primary buttons)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: GalacticColors.textWhite,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: GalacticSpacing.xl,
            vertical: GalacticSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: GalacticRadii.radius8,
          ),
          textStyle: GalacticTypography.btnText,
          minimumSize: const Size(140, 48),
        ),
      ),

      // Outlined button theme (secondary buttons)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: GalacticColors.textWhite,
          side: const BorderSide(
            color: GalacticColors.borderPurple,
            width: 1.5,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: GalacticSpacing.xl,
            vertical: GalacticSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: GalacticRadii.radius8,
          ),
          textStyle: GalacticTypography.btnText,
          minimumSize: const Size(140, 48),
        ),
      ),

      // Text button theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: GalacticColors.textPurple,
          padding: const EdgeInsets.symmetric(
            horizontal: GalacticSpacing.md,
            vertical: GalacticSpacing.sm,
          ),
          textStyle: GalacticTypography.labelLarge,
        ),
      ),

      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: GalacticColors.bgOxfordBlue,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: GalacticSpacing.lg,
          vertical: GalacticSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: GalacticRadii.radius8,
          borderSide: const BorderSide(
            color: GalacticColors.borderPurple,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: GalacticRadii.radius8,
          borderSide: const BorderSide(
            color: GalacticColors.borderPurpleAlpha50,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: GalacticRadii.radius8,
          borderSide: const BorderSide(
            color: GalacticColors.gradientPurple1,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: GalacticRadii.radius8,
          borderSide: const BorderSide(
            color: GalacticColors.error,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: GalacticRadii.radius8,
          borderSide: const BorderSide(
            color: GalacticColors.error,
            width: 2,
          ),
        ),
        labelStyle: GalacticTypography.bodyMedium.copyWith(
          color: GalacticColors.textWhiteAlpha50,
        ),
        hintStyle: GalacticTypography.bodyMedium.copyWith(
          color: GalacticColors.textWhiteAlpha50,
        ),
        errorStyle: GalacticTypography.bodySmall.copyWith(
          color: GalacticColors.error,
        ),
        floatingLabelStyle: GalacticTypography.labelMedium.copyWith(
          color: GalacticColors.gradientPurple1,
        ),
        prefixIconColor: GalacticColors.textWhiteAlpha50,
        suffixIconColor: GalacticColors.textWhiteAlpha50,
      ),

      // Text theme matching CSS typography exactly
      textTheme: TextTheme(
        displayLarge: GalacticTypography.displayLarge,
        displayMedium: GalacticTypography.displayMedium,
        displaySmall: GalacticTypography.displaySmall,
        headlineLarge: GalacticTypography.headlineLarge,
        headlineMedium: GalacticTypography.headlineMedium,
        headlineSmall: GalacticTypography.headlineSmall,
        titleLarge: GalacticTypography.titleLarge,
        titleMedium: GalacticTypography.titleMedium,
        titleSmall: GalacticTypography.titleSmall,
        bodyLarge: GalacticTypography.bodyLarge,
        bodyMedium: GalacticTypography.bodyMedium,
        bodySmall: GalacticTypography.bodySmall,
        labelLarge: GalacticTypography.labelLarge,
        labelMedium: GalacticTypography.labelMedium,
        labelSmall: GalacticTypography.labelSmall,
      ).apply(
        bodyColor: GalacticColors.textWhite,
        displayColor: GalacticColors.textWhite,
      ),

      // Icon theme
      iconTheme: const IconThemeData(
        color: GalacticColors.textWhite,
        size: 24,
      ),

      // Divider theme
      dividerTheme: DividerThemeData(
        color: GalacticColors.borderPurpleAlpha50,
        thickness: 1,
        space: GalacticSpacing.lg,
      ),

      // Chip theme
      chipTheme: ChipThemeData(
        backgroundColor: GalacticColors.bgOxfordBlue,
        selectedColor: GalacticColors.gradientPurple1.withValues(alpha: 0.3),
        disabledColor: GalacticColors.bgJet,
        labelStyle: GalacticTypography.labelMedium,
        secondaryLabelStyle: GalacticTypography.labelMedium.copyWith(
          color: GalacticColors.textWhite,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: GalacticSpacing.md,
          vertical: GalacticSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radiusCircle,
          side: const BorderSide(
            color: GalacticColors.borderPurpleAlpha50,
            width: 1,
          ),
        ),
        side: const BorderSide(
          color: GalacticColors.borderPurpleAlpha50,
          width: 1,
        ),
        brightness: Brightness.dark,
      ),

      // Dialog theme
      dialogTheme: DialogThemeData(
        backgroundColor: GalacticColors.bgDarkPurple,
        elevation: 24,
        shadowColor: GalacticColors.shadowColorStrong,
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radius16,
          side: const BorderSide(
            color: GalacticColors.borderPurple,
            width: 1,
          ),
        ),
        titleTextStyle: GalacticTypography.headlineSmall,
        contentTextStyle: GalacticTypography.bodyMedium,
      ),

      // Bottom sheet theme
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: GalacticColors.bgDarkPurple,
        elevation: 24,
        shadowColor: GalacticColors.shadowColorStrong,
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radiusCardTop,
        ),
        modalBackgroundColor: GalacticColors.bgDarkPurple,
        dragHandleColor: GalacticColors.textWhiteAlpha50,
      ),

      // Navigation bar theme (mobile)
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: GalacticColors.bgDarkPurpleAlpha80,
        elevation: 0,
        indicatorColor: GalacticColors.gradientPurple1.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return GalacticTypography.labelSmall.copyWith(
                color: GalacticColors.gradientPurple1,
              );
            }
            return GalacticTypography.labelSmall.copyWith(
              color: GalacticColors.textWhiteAlpha50,
            );
          },
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(
                color: GalacticColors.gradientPurple1,
                size: 24,
              );
            }
            return const IconThemeData(
              color: GalacticColors.textWhiteAlpha50,
              size: 24,
            );
          },
        ),
        height: 72,
      ),

      // Tab bar theme
      tabBarTheme: TabBarThemeData(
        labelColor: GalacticColors.gradientPurple1,
        unselectedLabelColor: GalacticColors.textWhiteAlpha50,
        indicator: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: GalacticColors.gradientPurple1,
              width: 2,
            ),
          ),
        ),
        labelStyle: GalacticTypography.labelLarge,
        unselectedLabelStyle: GalacticTypography.labelLarge,
        dividerColor: Colors.transparent,
      ),

      // Progress indicator theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: GalacticColors.gradientPurple1,
        linearTrackColor: GalacticColors.borderPurple,
        circularTrackColor: GalacticColors.borderPurple,
      ),

      // Slider theme
      sliderTheme: SliderThemeData(
        activeTrackColor: GalacticColors.gradientPurple1,
        inactiveTrackColor: GalacticColors.borderPurple,
        thumbColor: GalacticColors.gradientPurple1,
        overlayColor: GalacticColors.glowPurple,
        valueIndicatorColor: GalacticColors.gradientPurple1,
        valueIndicatorTextStyle: GalacticTypography.labelSmall.copyWith(
          color: GalacticColors.textWhite,
        ),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
      ),

      // Switch theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return GalacticColors.gradientPurple1;
            }
            return GalacticColors.textWhiteAlpha50;
          },
        ),
        trackColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return GalacticColors.gradientPurple1.withValues(alpha: 0.5);
            }
            return GalacticColors.borderPurple;
          },
        ),
        overlayColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return GalacticColors.glowPurple;
            }
            return GalacticColors.shadowColor;
          },
        ),
      ),

      // Checkbox theme
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return GalacticColors.gradientPurple1;
            }
            return Colors.transparent;
          },
        ),
        checkColor: WidgetStateProperty.all(GalacticColors.textWhite),
        side: const BorderSide(
          color: GalacticColors.borderPurple,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radius3,
        ),
      ),

      // Radio theme
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return GalacticColors.gradientPurple1;
            }
            return GalacticColors.borderPurple;
          },
        ),
      ),

      // Floating action button theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: GalacticColors.gradientPurple1,
        foregroundColor: GalacticColors.textWhite,
        elevation: 8,
        focusElevation: 12,
        hoverElevation: 12,
        highlightElevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radius16,
        ),
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: GalacticSpacing.xl,
          vertical: GalacticSpacing.md,
        ),
      ),

      // Snack bar theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: GalacticColors.bgDarkPurple,
        contentTextStyle: GalacticTypography.bodyMedium,
        actionTextColor: GalacticColors.gradientPurple1,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radius12,
          side: const BorderSide(
            color: GalacticColors.borderPurpleAlpha50,
            width: 1,
          ),
        ),
        elevation: 8,
      ),

      // Tooltip theme
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: GalacticColors.bgJet,
          borderRadius: GalacticRadii.radius8,
          border: Border.all(
            color: GalacticColors.borderPurpleAlpha50,
            width: 1,
          ),
        ),
        textStyle: GalacticTypography.bodySmall,
        padding: const EdgeInsets.symmetric(
          horizontal: GalacticSpacing.md,
          vertical: GalacticSpacing.sm,
        ),
        preferBelow: false,
        verticalOffset: 8,
      ),

      // Material banner theme
      materialBannerTheme: MaterialBannerThemeData(
        backgroundColor: GalacticColors.bgDarkPurple,
        contentTextStyle: GalacticTypography.bodyMedium,
        leadingPadding: const EdgeInsets.all(GalacticSpacing.md),
        trailingPadding: const EdgeInsets.all(GalacticSpacing.md),
        padding: const EdgeInsets.all(GalacticSpacing.lg),
      ),

      // List tile theme
      listTileTheme: ListTileThemeData(
        textColor: GalacticColors.textWhite,
        iconColor: GalacticColors.textWhiteAlpha70,
        tileColor: Colors.transparent,
        selectedTileColor: GalacticColors.gradientPurple1.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radius8,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: GalacticSpacing.lg,
          vertical: GalacticSpacing.sm,
        ),
        titleTextStyle: GalacticTypography.titleMedium,
        subtitleTextStyle: GalacticTypography.bodySmall,
        leadingAndTrailingTextStyle: GalacticTypography.bodySmall,
      ),

      // Drawer theme
      drawerTheme: DrawerThemeData(
        backgroundColor: GalacticColors.bgDarkPurple,
        elevation: 16,
        shadowColor: GalacticColors.shadowColorStrong,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(GalacticRadii.radius16.y),
          ),
        ),
        width: 300,
      ),

      // Page transitions theme
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
        },
      ),

      // Visual density
      visualDensity: VisualDensity.adaptivePlatformDensity,

      // Use material3
      useMaterial3: true,
    );
  }

  /// Light theme (for completeness, though dark is default)
  static ThemeData get lightTheme {
    return darkTheme.copyWith(
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: GalacticColors.gradientPurple1,
        secondary: GalacticColors.gradientPink1,
        tertiary: GalacticColors.gradientCyan1,
        surface: Color(0xFFF5F0FF),
        surfaceContainerHighest: Color(0xFFEDE6FF),
        surfaceContainerHigh: Color(0xFFE5DCFF),
        surfaceContainer: Color(0xFFF5F0FF),
        surfaceContainerLow: Color(0xFFEDE6FF),
        surfaceContainerLowest: Colors.white,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFF1E1B3A),
        onSurfaceVariant: Color(0xFF5A547A),
        outline: GalacticColors.borderPurple,
        outlineVariant: GalacticColors.borderPurpleAlpha50,
        shadow: GalacticColors.shadowColor,
        scrim: GalacticColors.shadowColorStrong,
        inverseSurface: Color(0xFF1E1B3A),
        onInverseSurface: Colors.white,
        inversePrimary: GalacticColors.gradientPurple2,
        error: GalacticColors.error,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFFAF8FF),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: GalacticColors.shadowColor,
        shape: RoundedRectangleBorder(
          borderRadius: GalacticRadii.radius16,
          side: const BorderSide(
            color: GalacticColors.borderPurpleAlpha50,
            width: 1,
          ),
        ),
      ),
    );
  }
}