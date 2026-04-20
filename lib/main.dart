import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/state/providers.dart';
import 'package:workout_tracker/ui/home_screen.dart';
import 'package:workout_tracker/ui/theme/paper_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final override = await loadAppStateOverride();
  runApp(ProviderScope(
    overrides: [override],
    child: const WorkoutTrackerApp(),
  ));
}

class WorkoutTrackerApp extends StatelessWidget {
  const WorkoutTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: _buildTheme(PaperColors.light, Brightness.light),
      darkTheme: _buildTheme(PaperColors.dark, Brightness.dark),
      builder: (context, child) {
        final brightness = MediaQuery.platformBrightnessOf(context);
        final colors =
            brightness == Brightness.dark ? PaperColors.dark : PaperColors.light;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: brightness == Brightness.dark
                ? Brightness.light
                : Brightness.dark,
            systemNavigationBarColor: colors.paper,
            systemNavigationBarIconBrightness:
                brightness == Brightness.dark ? Brightness.light : Brightness.dark,
          ),
          child: PaperTheme(colors: colors, child: child!),
        );
      },
      home: const HomeScreen(),
    );
  }

  ThemeData _buildTheme(PaperColors c, Brightness b) {
    return ThemeData(
      brightness: b,
      scaffoldBackgroundColor: c.paper,
      canvasColor: c.paper,
      colorScheme: ColorScheme(
        brightness: b,
        primary: c.ink,
        onPrimary: c.paper,
        secondary: c.tea,
        onSecondary: c.paper,
        error: c.rose,
        onError: c.paper,
        surface: c.paper,
        onSurface: c.ink,
      ),
      useMaterial3: true,
      splashFactory: NoSplash.splashFactory,
      dividerColor: c.paperEdge,
    );
  }
}
