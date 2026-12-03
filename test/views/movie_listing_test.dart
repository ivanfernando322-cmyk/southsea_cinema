import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/movie_listing.dart';

const Movie testMovie = Movie(
  id: 'test-movie',
  title: 'Test Movie',
  synopsis: 'A test movie synopsis.',
  ageRating: 'PG',
  screeningTime: 'Monday 18:00',
  ticketPrice: 10.0,
  posterImagePath: 'assets/images/interstellar.jpg',
);

void main() {
  setUp(() {
    BasketRepository.instance.clear();
  });

  Future<void> pumpMovieListing(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MovieListing(movie: testMovie),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('MovieListing widget tests', () {
    testWidgets('shows film details and formatted price',
        (WidgetTester tester) async {
      await pumpMovieListing(tester);

      expect(find.text('Test Movie'), findsOneWidget);
      expect(find.text('Rated PG  |  Monday 18:00'), findsOneWidget);
      expect(find.text('A test movie synopsis.'), findsOneWidget);
      expect(find.text('£10.00'), findsWidgets);
    });

    testWidgets('starts with one ticket and a £10 subtotal',
        (WidgetTester tester) async {
      await pumpMovieListing(tester);

      expect(find.text('Tickets selected: 1'), findsOneWidget);
      expect(find.text('£10.00'), findsWidgets);
    });

    testWidgets('choosing three tickets updates quantity and subtotal',
        (WidgetTester tester) async {
      await pumpMovieListing(tester);

      await tester.tap(find.byType(DropdownMenu<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3').last);
      await tester.pumpAndSettle();

      expect(find.text('Tickets selected: 3'), findsOneWidget);
      expect(find.text('£30.00'), findsOneWidget);
    });

    testWidgets('adding to order adds quantity three and shows confirmation',
        (WidgetTester tester) async {
      await pumpMovieListing(tester);

      await tester.tap(find.byType(DropdownMenu<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add to order'));
      await tester.pumpAndSettle();

      final List<BasketItem> items = BasketRepository.instance.getItems();
      expect(items.length, 1);
      expect(items.first.movie, testMovie);
      expect(items.first.quantity, 3);
      expect(find.text('Added 3 tickets to basket'), findsOneWidget);
    });

    testWidgets('menu drawer shows navigation entries',
        (WidgetTester tester) async {
      await pumpMovieListing(tester);

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('My Basket'), findsOneWidget);
      expect(find.text('My Settings'), findsOneWidget);
    });
  });
}
