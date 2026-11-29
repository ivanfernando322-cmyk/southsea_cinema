import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  const Booking booking = Booking(
    bookingNumber: 1004,
    summary: '2 x Interstellar',
    total: 15.00,
    date: '01/01/2026 09:05',
  );

  test('New bookings omit database ids and convert to map', () {
    expect(booking.id, isNull);
    expect(booking.toMap(), <String, Object?>{
      'booking_number': 1004,
      'summary': '2 x Interstellar',
      'total': 15.00,
      'date': '01/01/2026 09:05',
    });
  });

  test('A database map converts back into a booking', () {
    final Map<String, Object?> row = <String, Object?>{
      'id': 7,
      'booking_number': 1010,
      'summary': '1 x The Lion King',
      'total': 7.5,
      'date': '02/01/2026 10:20',
    };
    final Booking restored = Booking.fromMap(row);

    expect(restored.id, 7);
    expect(restored.bookingNumber, 1010);
    expect(restored.summary, '1 x The Lion King');
    expect(restored.total, 7.5);
    expect(restored.date, '02/01/2026 10:20');
    expect(restored.toMap(), row);
  });

  test('Whole-number SQLite totals become doubles', () {
    final Map<String, Object?> row = booking.toMap();
    row['total'] = 6;
    final Booking restored = Booking.fromMap(row);

    expect(restored.total, 6.0);
    expect(restored.total, isA<double>());
  });
}
