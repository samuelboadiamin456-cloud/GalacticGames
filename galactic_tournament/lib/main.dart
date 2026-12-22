import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme/app_theme.dart';
import 'theme/design_tokens.dart';
import 'features/home/presentation/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: GalacticColors.bgDarkPurple,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const GalacticTournamentApp());
}

class GalacticTournamentApp extends StatelessWidget {
  const GalacticTournamentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galactic Tournament',
      debugShowCheckedModeBanner: false,
      theme: GalacticTheme.darkTheme,
      darkTheme: GalacticTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: const HomeScreen(),
      builder: (context, child) {
        // Apply global text scaling limit
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.of(context).textScaler.scale(1.0).clamp(0.8, 1.2),
            ),
          ),
          child: ScrollConfiguration(
            behavior: const _GalacticScrollBehavior(),
            child: child!,
          ),
        );
      },
    );
  }
}

class _GalacticScrollBehavior extends ScrollBehavior {
  const _GalacticScrollBehavior();

  Widget buildViewportChrome(
    BuildContext context,
    Widget child,
    AxisDirection axisDirection,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}