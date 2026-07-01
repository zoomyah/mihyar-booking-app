import 'package:flutter_test/flutter_test.dart';
import 'package:mihyar/data/mock/mock_repositories.dart';
import 'package:mihyar/data/mock/seed.dart';
import 'package:mihyar/domain/models/models.dart';

void main() {
  group('MockBookingRepository — slot conflict detection', () {
    test('creating two bookings on the same slot throws on the second', () async {
      final repo = MockBookingRepository();
      final start = DateTime(2026, 7, 15, 10, 0);

      final input = BookingInput(
        providerId: 'p3',
        providerName: 'Dental',
        serviceName: 'Cleaning',
        start: start,
        total: 150,
      );

      final first = await repo.createBooking(input);
      expect(first.status, BookingStatus.confirmed);

      // Same provider + same start must conflict.
      expect(
        () => repo.createBooking(input),
        throwsA(isA<Exception>()),
      );

      // A different slot for the same provider should NOT conflict.
      final other = await repo.createBooking(
        BookingInput(
          providerId: input.providerId,
          providerName: input.providerName,
          serviceName: input.serviceName,
          start: start.add(const Duration(hours: 1)),
          total: input.total,
        ),
      );
      expect(other.status, BookingStatus.confirmed);
    });

    test('total price is preserved on the created booking', () async {
      final repo = MockBookingRepository();
      final booking = await repo.createBooking(
        BookingInput(
          providerId: 'p1',
          providerName: 'Salon',
          serviceName: 'Haircut',
          start: DateTime(2026, 8, 1, 12, 0),
          total: 250,
        ),
      );
      expect(booking.total, 250);
    });
  });

  group('MockBookingRepository — cancel transitions status', () {
    test('cancelBooking moves a booking to cancelled', () async {
      final repo = MockBookingRepository();
      final booking = await repo.createBooking(
        BookingInput(
          providerId: 'p1',
          providerName: 'Salon',
          serviceName: 'Haircut',
          start: DateTime(2026, 9, 1, 12, 0),
          total: 80,
        ),
      );
      expect(booking.status.isConfirmed, isTrue);

      await repo.cancelBooking(booking.id);
      final list = await repo.myBookings();
      final target = list.firstWhere((b) => b.id == booking.id);
      expect(target.status.isCancelled, isTrue);
    });
  });

  group('seedSlots — generation', () {
    test('returns empty list on weekend (Saturday/Sunday)', () {
      final saturday = DateTime(2026, 7, 4); // 2026-07-04 is a Saturday
      final slots = seedSlots('p1', saturday);
      expect(slots, isEmpty);
    });

    test('generates a fixed number of slots on a weekday', () {
      final wednesday = DateTime(2026, 7, 1); // Wednesday
      final slots = seedSlots('p1', wednesday);
      expect(slots.length, 9);
      // Each slot has a valid hour 10..18.
      for (final s in slots) {
        expect(s.start.hour, greaterThanOrEqualTo(10));
        expect(s.start.hour, lessThanOrEqualTo(18));
      }
    });

    test('is deterministic for the same provider + date', () {
      final date = DateTime(2026, 7, 2);
      final a = seedSlots('p3', date);
      final b = seedSlots('p3', date);
      expect(a.map((s) => s.available).toList(),
          b.map((s) => s.available).toList());
    });
  });

  group('BookingStatus transitions', () {
    test('a cancelled booking is considered cancelled and not confirmed', () {
      final b = Booking(
        id: 'x',
        providerId: 'p1',
        providerName: 'Salon',
        serviceName: 'Cut',
        start: DateTime.now(),
        total: 50,
        status: BookingStatus.cancelled,
      );
      expect(b.status.isCancelled, isTrue);
      expect(b.status.isConfirmed, isFalse);
      expect(b.status.isCompleted, isFalse);
    });
  });
}
