import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

const Movie testMovie = Movie(
  id: 'test-film',
  title: 'Test Film',
  synopsis: 'A film used for widget testing.',
  ageRating: 'PG',
  screeningTime: 'Monday 1 Jan 2027, 18:00',
  ticketPrice: 7.5,
  posterImagePath: 'assets/images/interstellar.jpg',
);

void main() {
  group('MovieCard widget tests', () {
    testWidgets('shows film details and the Book tickets button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MovieCard(movie: testMovie),
          ),
        ),
      );

      expect(find.text('Test Film'), findsOneWidget);
      expect(find.text('Rated PG'), findsOneWidget);
      expect(find.text('A film used for widget testing.'), findsOneWidget);
      expect(find.text('Monday 1 Jan 2027, 18:00'), findsOneWidget);
      expect(find.text('£7.50'), findsOneWidget);
      expect(find.text('Book tickets'), findsOneWidget);
    });

    testWidgets('Book tickets opens the matching movie listing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MovieCard(movie: testMovie),
          ),
        ),
      );

      await tester.tap(find.text('Book tickets'));
      await tester.pumpAndSettle();

      expect(find.text('Test Film'), findsOneWidget);
      expect(find.text('Tickets selected: 1'), findsOneWidget);
    });
  });
}
