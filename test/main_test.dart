import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/main.dart' as app;
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/views/basket_screen.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_screen.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  group('App smoke tests', () {
    test('Android is supported', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(app.isSupportedPlatform(), isTrue);
      debugDefaultTargetPlatformOverride = null;
    });

    test('Other platforms are not supported', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(app.isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(app.isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(app.isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      expect(app.isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('The unsupported platform screen explains what to do',
        (WidgetTester tester) async {
      await tester.pumpWidget(const app.UnsupportedPlatformApp());
      expect(find.textContaining('Android emulator'), findsOneWidget);
    });

    testWidgets('App displays HomeView with the cinema title',
        (WidgetTester tester) async {
      await tester.pumpWidget(const app.SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsOneWidget);
      expect(find.text('Southsea Cinema'), findsOneWidget);
    });

    testWidgets('Home page displays a movie card for each film',
        (WidgetTester tester) async {
      await tester.pumpWidget(const app.SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.byType(MovieCard), findsNWidgets(2));
      expect(find.text('Interstellar'), findsOneWidget);
      expect(find.text('The Lion King'), findsOneWidget);
    });

    testWidgets('Home page displays prices and booking buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(const app.SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.text('£7.50'), findsNWidgets(2));
      expect(find.text('Book tickets'), findsNWidgets(2));
    });

    testWidgets('theme changes to light only after Save Settings',
        (WidgetTester tester) async {
      await tester.pumpWidget(const app.SouthseaCinemaApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Settings'));
      await tester.pumpAndSettle();

      MaterialApp materialApp =
          tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);

      await tester.tap(find.byKey(const Key('dark_mode_switch')));
      await tester.pump();

      materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);

      await tester.tap(find.text('Save Settings'));
      await tester.pumpAndSettle();

      materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.light);
    });

    testWidgets('SouthseaCinemaApp starts in requested light mode',
        (WidgetTester tester) async {
      await tester
          .pumpWidget(const app.SouthseaCinemaApp(themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      final MaterialApp materialApp =
          tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.light);
    });
  });

  group('Saved theme mode tests', () {
    test('loadSavedThemeMode returns dark when nothing is saved', () async {
      final ThemeMode mode = await app.loadSavedThemeMode();
      expect(mode, ThemeMode.dark);
    });

    test('loadSavedThemeMode returns dark when prefDarkMode is true', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefDarkMode: true,
      });

      final ThemeMode mode = await app.loadSavedThemeMode();
      expect(mode, ThemeMode.dark);
    });

    test('loadSavedThemeMode returns light when prefDarkMode is false',
        () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefDarkMode: false,
      });

      final ThemeMode mode = await app.loadSavedThemeMode();
      expect(mode, ThemeMode.light);
    });

    testWidgets('SouthseaCinemaApp starts with loaded light mode',
        (WidgetTester tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefDarkMode: false,
      });

      final ThemeMode loadedMode = await app.loadSavedThemeMode();
      await tester.pumpWidget(app.SouthseaCinemaApp(themeMode: loadedMode));
      await tester.pumpAndSettle();

      final MaterialApp materialApp =
          tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.light);
    });
  });

  group('Startup and named-route coverage tests', () {
    testWidgets('Android startup uses saved light mode',
        (WidgetTester tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefDarkMode: false,
      });
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      try {
        // Call app.main to execute the real startup branch instead of pumping
        // SouthseaCinemaApp directly.
        await app.main();

        final MaterialApp materialApp =
            tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.themeMode, ThemeMode.light);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('Android startup defaults to dark mode',
        (WidgetTester tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      try {
        // app.main exercises the real preference loading and runApp startup.
        await app.main();

        final MaterialApp materialApp =
            tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(materialApp.themeMode, ThemeMode.dark);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('unsupported startup shows Android instruction',
        (WidgetTester tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

      try {
        // app.main exercises the unsupported-platform branch and runApp.
        await app.main();

        expect(find.textContaining('Android emulator'), findsOneWidget);
        expect(find.byType(HomeView), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('/basket named route opens BasketScreen',
        (WidgetTester tester) async {
      BasketRepository.instance.clear();
      sqfliteFfiInit();

      try {
        final Database database =
            await databaseFactoryFfiNoIsolate.openDatabase(
          inMemoryDatabasePath,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: CinemaDatabase.instance.createTables,
          ),
        );
        CinemaDatabase.instance.setDatabase(database);

        await tester.pumpWidget(const app.SouthseaCinemaApp());
        await tester.pumpAndSettle();

        final BuildContext context = tester.element(find.byType(HomeView));
        Navigator.of(context).pushNamed('/basket');
        await tester.pumpAndSettle();

        expect(find.byType(BasketScreen), findsOneWidget);
      } finally {
        await CinemaDatabase.instance.close();
        BasketRepository.instance.clear();
      }
    });
  });
}
