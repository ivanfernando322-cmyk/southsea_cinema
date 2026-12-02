import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/basket_screen.dart';
import 'package:southsea_cinema/views/settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool isSupportedPlatform() {
  if (kIsWeb) {
    return false;
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return true;
  }
  return false;
}

ThemeData buildSouthseaLightTheme() {
  return ThemeData.light().copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: cinemaLightSurface,
      foregroundColor: cinemaLightFont,
      iconTheme: IconThemeData(color: cinemaBrand),
      titleTextStyle: TextStyle(
        color: cinemaLightFont,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      elevation: 0,
    ),
    scaffoldBackgroundColor: cinemaLightBackground,
    colorScheme: const ColorScheme.light(
      primary: cinemaBrand,
      onPrimary: cinemaBackground,
      surface: cinemaLightSurface,
      onSurface: cinemaLightFont,
      onSurfaceVariant: cinemaLightFontMuted,
    ),
  );
}

ThemeData buildSouthseaDarkTheme() {
  return ThemeData.dark().copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: cinemaSurface,
      iconTheme: IconThemeData(color: cinemaBrand),
      titleTextStyle: cinemaHeaderStyle,
      elevation: 0,
    ),
    scaffoldBackgroundColor: cinemaBackground,
    colorScheme: const ColorScheme.dark(
      primary: cinemaBrand,
      onPrimary: cinemaFontWhite,
      surface: cinemaSurface,
      onSurface: cinemaFontWhite,
      onSurfaceVariant: cinemaFontMuted,
    ),
  );
}

Future<ThemeMode> loadSavedThemeMode() async {
  final SharedPreferencesAsync prefs = SharedPreferencesAsync();
  final bool? darkMode = await prefs.getBool(prefDarkMode);

  if (darkMode == false) {
    return ThemeMode.light;
  }
  return ThemeMode.dark;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (isSupportedPlatform()) {
    final ThemeMode savedThemeMode = await loadSavedThemeMode();
    runApp(SouthseaCinemaApp(themeMode: savedThemeMode));
  } else {
    runApp(const UnsupportedPlatformApp());
  }
}

class SouthseaCinemaApp extends StatefulWidget {
  final ThemeMode themeMode;

  const SouthseaCinemaApp({
    super.key,
    this.themeMode = ThemeMode.dark,
  });

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.themeMode;
  }

  void _changeThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Southsea Cinema & Arts Centre',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: buildSouthseaLightTheme(),
      darkTheme: buildSouthseaDarkTheme(),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeView(),
        '/basket': (context) => const BasketScreen(),
        '/settings': (context) => SettingsScreen(
              onThemeModeChanged: _changeThemeMode,
            ),
      },
    );
  }
}

class UnsupportedPlatformApp extends StatelessWidget {
  const UnsupportedPlatformApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'This app saves bookings with SQLite and is set up to run on '
              'Android only. Stop the app and run it on an Android emulator '
              'or device instead.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
