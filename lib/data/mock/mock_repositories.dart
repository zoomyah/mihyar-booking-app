import 'package:uuid/uuid.dart';

import '../../domain/models/models.dart';
import '../../domain/repositories.dart';
import 'seed.dart';

class _MockStore {
  _MockStore() {
    providers = seedProviders();
    services = seedServices();
    bookings = [];
  }
  late final List<ServiceProvider> providers;
  late final Map<String, List<Service>> services;
  late List<Booking> bookings;
  User? user;
}

final _MockStore _store = _MockStore();

class MockAuthRepository implements AuthRepository {
  @override
  Future<User?> currentUser() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _store.user;
  }

  @override
  Future<User> signIn(String email, String password) async {
    await Future.delayed(kMockLatency);
    if (email.isEmpty) {
      throw Exception('invalid-credentials');
    }
    final name = email.split('@').first;
    _store.user = User(
      id: 'u-${email.hashCode.abs()}',
      name: name[0].toUpperCase() + name.substring(1),
      email: email,
    );
    return _store.user!;
  }

  @override
  Future<User> register(String name, String email, String password) async {
    await Future.delayed(kMockLatency);
    _store.user = User(id: 'u-${email.hashCode.abs()}', name: name, email: email);
    return _store.user!;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 150));
    _store.user = null;
  }
}

class MockProviderRepository implements ProviderRepository {
  @override
  Future<List<ServiceProvider>> listProviders({
    String? category,
    String? search,
  }) async {
    await Future.delayed(kMockLatency);
    var list = List<ServiceProvider>.from(_store.providers);
    // Apply favorite flag from store (toggleable at runtime).
    list = list
        .map((p) => p.copyWith(favorite: _store.providers.firstWhere((s) => s.id == p.id).favorite))
        .toList();
    if (category != null && category != 'all') {
      list = list.where((p) => p.category == category).toList();
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = search.toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q) ||
              p.bio.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Future<ServiceProvider> getProvider(String id) async {
    await Future.delayed(kMockLatency);
    return _store.providers.firstWhere((p) => p.id == id,
        orElse: () => throw Exception('provider-not-found'));
  }

  @override
  Future<List<Service>> listServices(String providerId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _store.services[providerId] ?? [];
  }

  @override
  Future<List<TimeSlot>> listSlots(String providerId, DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final seeded = seedSlots(providerId, date);
    // Mark already-booked slots as unavailable.
    final booked = _store.bookings
        .where((b) =>
            b.providerId == providerId &&
            b.status != BookingStatus.cancelled &&
            b.start.day == date.day &&
            b.start.month == date.month &&
            b.start.year == date.year)
        .map((b) => DateTime(b.start.hour, b.start.minute))
        .toSet();
    return seeded
        .map((s) => booked.contains(DateTime(s.start.hour, s.start.minute))
            ? s.copyWith(available: false)
            : s)
        .toList();
  }

  /// Direct (non-interface) helpers used by the UI layer.
  ServiceProvider getById(String id) =>
      _store.providers.firstWhere((p) => p.id == id,
          orElse: () => throw Exception('provider-not-found'));

  void toggleFavorite(String id) {
    final i = _store.providers.indexWhere((p) => p.id == id);
    if (i >= 0) {
      _store.providers[i] = _store.providers[i].copyWith(
          favorite: !_store.providers[i].favorite);
    }
  }
}

class MockBookingRepository implements BookingRepository {
  final _uuid = const Uuid();

  @override
  Future<List<Booking>> myBookings() async {
    await Future.delayed(kMockLatency);
    return List<Booking>.from(_store.bookings)
      ..sort((a, b) => b.start.compareTo(a.start));
  }

  @override
  Future<Booking> createBooking(BookingInput input) async {
    await Future.delayed(kMockLatency);
    // Detect slot conflicts: reject if an active booking already occupies the slot.
    final conflict = _store.bookings.any((b) =>
        b.providerId == input.providerId &&
        b.status != BookingStatus.cancelled &&
        b.start == input.start);
    if (conflict) {
      throw Exception('slot-conflict');
    }
    final booking = Booking(
      id: _uuid.v4(),
      providerId: input.providerId,
      providerName: input.providerName,
      serviceName: input.serviceName,
      start: input.start,
      total: input.total,
      status: BookingStatus.confirmed,
    );
    _store.bookings.insert(0, booking);
    return booking;
  }

  @override
  Future<void> cancelBooking(String id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final i = _store.bookings.indexWhere((b) => b.id == id);
    if (i >= 0) {
      _store.bookings[i] =
          _store.bookings[i].copyWith(status: BookingStatus.cancelled);
    }
  }
}
