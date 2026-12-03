import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite/sqflite.dart' as sqflite_api;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    sqfliteFfiInit();
    sqflite_api.databaseFactory = databaseFactoryFfiNoIsolate;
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

  Booking buildBooking(int bookingNumber, String summary, double total) {
    return Booking(
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',
    );
  }

  test('insertBooking stores a booking and returns its id', () async {
    final int id = await CinemaDatabase.instance.insertBooking(
      buildBooking(1001, '1 x Interstellar', 7.50),
    );
    expect(id, greaterThan(0));

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings.length, 1);
    expect(bookings[0].id, id);
    expect(bookings[0].summary, '1 x Interstellar');
    expect(bookings[0].total, 7.50);
  });

  test('getNextBookingNumber increments the current maximum', () async {
    expect(await CinemaDatabase.instance.getNextBookingNumber(), 1001);

    await CinemaDatabase.instance.insertBooking(
      buildBooking(1005, 'Booking', 5.0),
    );
    expect(await CinemaDatabase.instance.getNextBookingNumber(), 1006);
  });

  test('getAllBookings returns highest booking number first', () async {
    await CinemaDatabase.instance.insertBooking(
      buildBooking(1001, 'First', 5.0),
    );
    await CinemaDatabase.instance.insertBooking(
      buildBooking(1003, 'Third', 9.0),
    );
    await CinemaDatabase.instance.insertBooking(
      buildBooking(1002, 'Second', 7.0),
    );

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings[0].bookingNumber, 1003);
    expect(bookings[1].bookingNumber, 1002);
    expect(bookings[2].bookingNumber, 1001);
  });

  test('real file database creates and seeds the bookings table', () async {
    // Use a temporary FFI database directory so _initDB and _createDB run
    // without affecting the project's normal database location.
    final Directory testDirectory =
        await Directory.systemTemp.createTemp('southsea_cinema_db_test');

    try {
      await CinemaDatabase.instance.close();
      CinemaDatabase.instance.setDatabase(null);
      await databaseFactoryFfiNoIsolate.setDatabasesPath(testDirectory.path);

      final Database database = await CinemaDatabase.instance.database;
      final String databasePath =
          path.join(testDirectory.path, 'cinema_data.db');

      expect(database.isOpen, isTrue);
      expect(File(databasePath).existsSync(), isTrue);

      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();

      expect(bookings.length, 3);
      expect(bookings[0].bookingNumber, 1003);
      expect(bookings[0].summary, '2 x Interstellar');
      expect(bookings[0].total, 15.0);
      expect(bookings[1].bookingNumber, 1002);
      expect(bookings[1].summary, '1 x The Lion King');
      expect(bookings[1].total, 7.5);
      expect(bookings[2].bookingNumber, 1001);
      expect(bookings[2].summary, '3 x Interstellar');
      expect(bookings[2].total, 22.5);
      expect(await CinemaDatabase.instance.getNextBookingNumber(), 1004);
    } finally {
      await CinemaDatabase.instance.close();
      CinemaDatabase.instance.setDatabase(null);
      if (await testDirectory.exists()) {
        await testDirectory.delete(recursive: true);
      }
    }
  });

  test('close completes with no open database and when called twice', () async {
    CinemaDatabase.instance.setDatabase(null);

    await expectLater(CinemaDatabase.instance.close(), completes);
    await expectLater(CinemaDatabase.instance.close(), completes);
    expect(CinemaDatabase.instance, isNotNull);
  });

  test('insertBooking throws when the bookings table is dropped', () async {
    final Database database = await CinemaDatabase.instance.database;
    await database.execute('DROP TABLE bookings');

    await expectLater(
      CinemaDatabase.instance.insertBooking(
        buildBooking(1001, 'Missing table booking', 5.0),
      ),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('getAllBookings returns an empty list on an empty database', () async {
    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();

    expect(bookings, isEmpty);
    expect(bookings.length, 0);
  });
}
