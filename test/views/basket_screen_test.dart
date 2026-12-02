import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:southsea_cinema/main.dart';

const Movie testMovie = Movie(
  id: 'test-film',
  title: 'Test Film',
  synopsis: 'A film used for testing.',
  ageRating: 'PG',
  screeningTime: 'Monday 1 Jan 2027, 18:00',
  ticketPrice: 10.0,
  posterImagePath: 'assets/images/interstellar.jpg',
);

const Movie secondMovie = Movie(
  id: 'second-film',
  title: 'Second Film',
  synopsis: 'Another film used for testing.',
  ageRating: 'U',
  screeningTime: 'Tuesday 2 Jan 2027, 15:00',
  ticketPrice: 6.0,
  posterImagePath: 'assets/images/lionking.jpg',
);

const Movie thirdMovie = Movie(
  id: 'third-film',
  title: 'Third Film',
  synopsis: 'A third film used for testing.',
  ageRating: '12A',
  screeningTime: 'Wednesday 3 Jan 2027, 20:00',
  ticketPrice: 8.0,
  posterImagePath: 'assets/images/interstellar.jpg',
);

void main() {
  setUp(() async {
    BasketRepository.instance.clear();
    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  group('BasketScreen widget tests', () {
    testWidgets('displays empty message when basket has no items',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('Checkout'), findsNothing);
    });

    testWidgets('renders items and totals', (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

      expect(find.text('Your basket'), findsOneWidget);
      expect(find.text('2 x Test Film'), findsOneWidget);
      expect(find.text('£20.00'), findsWidgets);
      expect(find.text('Checkout'), findsOneWidget);
    });

    testWidgets('removes an item when delete is pressed',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(BasketRepository.instance.getItems(), isEmpty);
    });

    testWidgets('Checkout saves the booking and clears the basket',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );
      await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

      await tester.runAsync(() async {
        await tester.tap(find.text('Checkout'));
        await tester.pumpAndSettle();
      });
      await tester.pumpAndSettle();

      final List<Booking>? bookings = await tester.runAsync(() async {
        return await CinemaDatabase.instance.getAllBookings();
      });
      await tester.pumpAndSettle();

      expect(bookings, isNotNull);
      if (bookings != null) {
        expect(bookings.length, 1);
        expect(bookings[0].bookingNumber, 1001);
        expect(bookings[0].summary, '2 x Test Film');
        expect(bookings[0].total, 20.0);
      }
      expect(BasketRepository.instance.getItems(), isEmpty);
      expect(find.text('Thanks, booking 1001 is confirmed'), findsOneWidget);
    });

    testWidgets('Checkout keeps the basket when saving fails',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.runAsync(() async {
        final Database database = await CinemaDatabase.instance.database;
        await database.execute('DROP TABLE bookings');
      });

      await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
      await tester.runAsync(() async {
        await tester.tap(find.text('Checkout'));
        await tester.pumpAndSettle();
      });
      await tester.pumpAndSettle();

      expect(BasketRepository.instance.getItems().length, 1);
      expect(find.text('2 x Test Film'), findsOneWidget);
      expect(
        find.textContaining('Could not save your booking'),
        findsOneWidget,
      );
    });

    testWidgets('Basket page lists past bookings highest number first',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1001,
            summary: '1 x Interstellar',
            total: 7.50,
            date: '01/01/2026 10:00',
          ),
        );
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1002,
            summary: '2 x The Lion King',
            total: 15.00,
            date: '02/01/2026 11:00',
          ),
        );
        await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('Booking #1002'), findsOneWidget);
      expect(find.text('Booking #1001'), findsOneWidget);
      expect(find.text('2 x The Lion King'), findsOneWidget);
      final double newestY = tester.getTopLeft(find.text('Booking #1002')).dy;
      final double oldestY = tester.getTopLeft(find.text('Booking #1001')).dy;
      expect(newestY, lessThan(oldestY));
    });

    testWidgets('Basket page shows a message when there are no bookings',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(const MaterialApp(home: BasketScreen()));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('No bookings yet'), findsOneWidget);
    });

    testWidgets('deleting the middle film leaves the other two',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 1),
      );
      BasketRepository.instance.addItem(
        const BasketItem(movie: secondMovie, quantity: 2),
      );
      BasketRepository.instance.addItem(
        const BasketItem(movie: thirdMovie, quantity: 3),
      );

      await tester.pumpWidget(const MaterialApp(home: BasketScreen()));

      expect(find.byIcon(Icons.delete_outline), findsNWidgets(3));
      expect(find.text('2 x Second Film'), findsOneWidget);

      await tester.tap(find.byKey(const Key('delete_item_1')));
      await tester.pump();

      expect(find.text('1 x Test Film'), findsOneWidget);
      expect(find.text('2 x Second Film'), findsNothing);
      expect(find.text('3 x Third Film'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsNWidgets(2));
      expect(find.byKey(const Key('delete_item_2')), findsNothing);
      expect(BasketRepository.instance.getItems().length, 2);
    });

    testWidgets('basket text is readable in light and dark themes',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 1),
      );

      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaLightTheme(),
        home: const BasketScreen(),
      ));
      await tester.pumpAndSettle();

      final ThemeData lightTheme = buildSouthseaLightTheme();
      expect(
          lightTheme.colorScheme.onSurface.computeLuminance(), lessThan(0.5));
      expect(
          lightTheme.colorScheme.surface.computeLuminance(), greaterThan(0.5));

      await tester.pumpWidget(MaterialApp(
        theme: buildSouthseaDarkTheme(),
        darkTheme: buildSouthseaDarkTheme(),
        themeMode: ThemeMode.dark,
        home: const BasketScreen(),
      ));
      await tester.pumpAndSettle();

      final ThemeData darkTheme = buildSouthseaDarkTheme();
      expect(
          darkTheme.colorScheme.onSurface.computeLuminance(), greaterThan(0.5));
      expect(darkTheme.colorScheme.surface.computeLuminance(), lessThan(0.5));
    });
  });
}
