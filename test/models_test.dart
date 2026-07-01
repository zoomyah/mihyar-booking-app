import 'package:flutter_test/flutter_test.dart';
import 'package:mihyar/domain/models/models.dart';

void main() {
  group('ServiceProvider', () {
    test('copyWith updates only specified fields', () {
      final p = ServiceProvider(
        id: 'p1',
        name: 'Salon',
        category: 'salon',
        rating: 4.5,
        reviewsCount: 10,
        gallery: const ['a', 'b'],
        bio: 'bio',
        favorite: false,
        distanceKm: 1.2,
      );
      final updated = p.copyWith(favorite: true, rating: 4.9);
      expect(updated.favorite, isTrue);
      expect(updated.rating, 4.9);
      // untouched fields preserved
      expect(updated.name, 'Salon');
      expect(updated.id, 'p1');
      expect(updated.gallery, ['a', 'b']);
      expect(updated.distanceKm, 1.2);
    });

    test('fromJson/toJson round-trips correctly', () {
      final json = {
        'id': 'p2',
        'name': 'Clinic',
        'category': 'dental',
        'rating': 4.8,
        'reviewsCount': 200,
        'coverUrl': 'https://example.com/cover.jpg',
        'gallery': ['g1', 'g2', 'g3'],
        'bio': 'A clinic',
        'distanceKm': 3.4,
        'favorite': true,
        'location': 'Tower',
      };
      final p = ServiceProvider.fromJson(json);
      expect(p.id, 'p2');
      expect(p.rating, 4.8);
      expect(p.gallery.length, 3);
      expect(p.favorite, isTrue);
      expect(p.location, 'Tower');

      final encoded = p.toJson();
      expect(encoded['name'], 'Clinic');
      expect(encoded['gallery'], isA<List>());
      // round-trip
      final decoded = ServiceProvider.fromJson(encoded);
      expect(decoded.id, p.id);
      expect(decoded.name, p.name);
      expect(decoded.rating, p.rating);
      expect(decoded.gallery, p.gallery);
      expect(decoded.favorite, p.favorite);
      expect(decoded.location, p.location);
    });
  });

  group('Service', () {
    test('copyWith and json round-trip', () {
      const s = Service(
        id: 's1',
        name: 'Haircut',
        durationMin: 45,
        price: 80,
        icon: '✂',
      );
      final copy = s.copyWith(price: 100);
      expect(copy.price, 100);
      expect(copy.name, 'Haircut');
      expect(copy.durationMin, 45);

      final encoded = s.toJson();
      final decoded = Service.fromJson(encoded);
      expect(decoded.name, s.name);
      expect(decoded.price, s.price);
      expect(decoded.icon, s.icon);
    });
  });

  group('Booking', () {
    test('status transitions via copyWith', () {
      final now = DateTime(2026, 6, 30, 10, 0);
      final b = Booking(
        id: 'b1',
        providerId: 'p1',
        providerName: 'Salon',
        serviceName: 'Haircut',
        start: now,
        total: 80,
        status: BookingStatus.confirmed,
      );

      final cancelled = b.copyWith(status: BookingStatus.cancelled);
      expect(cancelled.status, BookingStatus.cancelled);
      expect(cancelled.id, 'b1');
      expect(cancelled.total, 80);

      final completed = b.copyWith(status: BookingStatus.completed);
      expect(completed.status.isCompleted, isTrue);
      expect(completed.status.isCancelled, isFalse);
    });

    test('toJson encodes status name and fromJson decodes it', () {
      final b = Booking(
        id: 'b2',
        providerId: 'p2',
        providerName: 'Clinic',
        serviceName: 'Cleaning',
        start: DateTime(2026, 7, 1, 9, 30),
        total: 150,
        status: BookingStatus.pending,
      );
      final json = b.toJson();
      expect(json['status'], 'pending');
      final decoded = Booking.fromJson(json);
      expect(decoded.status, BookingStatus.pending);
      expect(decoded.start, b.start);
    });

    test('BookingStatusX.fromString handles unknown as pending', () {
      expect(BookingStatusX.fromString('confirmed'), BookingStatus.confirmed);
      expect(BookingStatusX.fromString('nope'), BookingStatus.pending);
    });
  });

  group('User', () {
    test('copyWith preserves identity', () {
      const u = User(id: 'u1', name: 'Ali', email: 'ali@x.com');
      final updated = u.copyWith(avatar: 'url');
      expect(updated.id, 'u1');
      expect(updated.avatar, 'url');
      expect(updated.name, 'Ali');
      // equality by id
      expect(u == updated, isTrue);
      expect(u.hashCode, updated.hashCode);
    });
  });

  group('TimeSlot', () {
    test('end is computed from start', () {
      final s = DateTime(2026, 6, 30, 11, 0);
      final slot = TimeSlot(start: s);
      expect(slot.end, s.add(const Duration(minutes: 30)));
    });

    test('copyWith toggles availability', () {
      final slot = TimeSlot(start: DateTime.now(), available: true);
      expect(slot.copyWith(available: false).available, isFalse);
    });
  });
}
