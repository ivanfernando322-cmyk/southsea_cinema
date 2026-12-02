import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_screen.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  group('App smoke tests', () {
    test('Android is supported', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(isSupportedPlatform(), isTrue);
      debugDefaultTargetPlatformOverride = null;
    });

    test('Other platforms are not supported', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      expect(isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('The unsupported platform screen explains what to do',
        (WidgetTester tester) async {
      await tester.pumpWidget(const UnsupportedPlatformApp());
      expect(find.textContaining('Android emulator'), findsOneWidget);
    });

    testWidgets('App displays HomeView with the cinema title',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsOneWidget);
      expect(find.text('Southsea Cinema'), findsOneWidget);
    });

    testWidgets('Home page displays a movie card for each film',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.byType(MovieCard), findsNWidgets(2));
      expect(find.text('Interstellar'), findsOneWidget);
      expect(find.text('The Lion King'), findsOneWidget);
    });

    testWidgets('Home page displays prices and booking buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.text('£7.50'), findsNWidgets(2));
      expect(find.text('Book tickets'), findsNWidgets(2));
    });

    testWidgets('theme changes to light only after Save Settings',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Settings'));
      await tester.pumpAndSettle();

      MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);

      await tester.tap(find.byKey(const Key('dark_mode_switch')));
      await tester.pump();

      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);

      await tester.tap(find.text('Save Settings'));
      await tester.pumpAndSettle();

      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
    });

    testWidgets('SouthseaCinemaApp starts in requested light mode',
        (WidgetTester tester) async {
      await tester
          .pumpWidget(const SouthseaCinemaApp(themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      final MaterialApp app =
          tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
    });
  });

  group('Saved theme mode tests', () {
    test('loadSavedThemeMode returns dark when nothing is saved', () async {
      final ThemeMode mode = await loadSavedThemeMode();
      expect(mode, ThemeMode.dark);
    });

    test('loadSavedThemeMode returns dark when prefDarkMode is true', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefDarkMode: true,
      });

      final ThemeMode mode = await loadSavedThemeMode();
      expect(mode, ThemeMode.dark);
    });

    test('loadSavedThemeMode returns light when prefDarkMode is false',
        () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefDarkMode: false,
      });

      final ThemeMode mode = await loadSavedThemeMode();
      expect(mode, ThemeMode.light);
    });

    testWidgets('SouthseaCinemaApp starts with loaded light mode',
        (WidgetTester tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefDarkMode: false,
      });

      final ThemeMode loadedMode = await loadSavedThemeMode();
      await tester.pumpWidget(SouthseaCinemaApp(themeMode: loadedMode));
      await tester.pumpAndSettle();

      final MaterialApp app =
          tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
    });
  });
}
