import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

const Movie readabilityMovie = Movie(
  id: 'readability',
  title: 'Readability Film',
  synopsis: 'Readable text on a themed card.',
  ageRating: 'PG',
  screeningTime: 'Monday 18:00',
  ticketPrice: 7.50,
  posterImagePath: 'assets/images/interstellar.jpg',
);

void main() {
  group('Light and dark text readability', () {
    testWidgets('movie card keeps dark text on light and light text on dark',
        (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaLightTheme(),
        home: const Scaffold(body: MovieCard(movie: readabilityMovie)),
      ));

      ThemeData lightTheme = buildSouthseaLightTheme();
      expect(
          lightTheme.colorScheme.onSurface.computeLuminance(), lessThan(0.5));
      expect(
          lightTheme.colorScheme.surface.computeLuminance(), greaterThan(0.5));

      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaDarkTheme(),
        darkTheme: buildSouthseaDarkTheme(),
        themeMode: ThemeMode.dark,
        home: const Scaffold(body: MovieCard(movie: readabilityMovie)),
      ));

      ThemeData darkTheme = buildSouthseaDarkTheme();
      expect(
          darkTheme.colorScheme.onSurface.computeLuminance(), greaterThan(0.5));
      expect(darkTheme.colorScheme.surface.computeLuminance(), lessThan(0.5));
    });

    testWidgets('primary button keeps readable text on its colour',
        (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaLightTheme(),
        home: Scaffold(
          body: PrimaryButton(label: 'Book', onPressed: () {}),
        ),
      ));

      ThemeData lightTheme = buildSouthseaLightTheme();
      expect(
          lightTheme.colorScheme.onPrimary.computeLuminance(), lessThan(0.5));

      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaDarkTheme(),
        darkTheme: buildSouthseaDarkTheme(),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: PrimaryButton(label: 'Book', onPressed: () {}),
        ),
      ));

      ThemeData darkTheme = buildSouthseaDarkTheme();
      expect(
          darkTheme.colorScheme.onPrimary.computeLuminance(), greaterThan(0.5));
    });

    testWidgets('navigation drawer keeps readable surfaces and text',
        (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaLightTheme(),
        home: const Scaffold(drawer: NavDrawer(), body: SizedBox()),
      ));

      await tester.pump();
      ThemeData lightTheme = buildSouthseaLightTheme();
      expect(
          lightTheme.colorScheme.onSurface.computeLuminance(), lessThan(0.5));
      expect(
          lightTheme.colorScheme.surface.computeLuminance(), greaterThan(0.5));

      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaDarkTheme(),
        darkTheme: buildSouthseaDarkTheme(),
        themeMode: ThemeMode.dark,
        home: const Scaffold(drawer: NavDrawer(), body: SizedBox()),
      ));

      await tester.pump();
      ThemeData darkTheme = buildSouthseaDarkTheme();
      expect(
          darkTheme.colorScheme.onSurface.computeLuminance(), greaterThan(0.5));
      expect(darkTheme.colorScheme.surface.computeLuminance(), lessThan(0.5));
    });

    testWidgets('app bar keeps readable title text',
        (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaLightTheme(),
        home: Scaffold(appBar: AppBar(title: const Text('Southsea Cinema'))),
      ));

      ThemeData lightTheme = buildSouthseaLightTheme();
      final Color lightTitle = lightTheme.appBarTheme.titleTextStyle!.color!;
      expect(lightTitle.computeLuminance(), lessThan(0.5));
      expect(lightTheme.appBarTheme.backgroundColor!.computeLuminance(),
          greaterThan(0.5));

      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaDarkTheme(),
        darkTheme: buildSouthseaDarkTheme(),
        themeMode: ThemeMode.dark,
        home: Scaffold(appBar: AppBar(title: const Text('Southsea Cinema'))),
      ));

      ThemeData darkTheme = buildSouthseaDarkTheme();
      final Color darkTitle = darkTheme.appBarTheme.titleTextStyle!.color!;
      expect(darkTitle.computeLuminance(), greaterThan(0.5));
      expect(darkTheme.appBarTheme.backgroundColor!.computeLuminance(),
          lessThan(0.5));
    });
  });
}
