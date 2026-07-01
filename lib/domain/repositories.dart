import 'models/models.dart';

/// Abstract repository contracts — swappable between mock and Firebase backends.
/// See architecture doc section 4.
abstract class AuthRepository {
  Future<User?> currentUser();
  Future<User> signIn(String email, String password);
  Future<User> register(String name, String email, String password);
  Future<void> signOut();
}

abstract class ProviderRepository {
  Future<List<ServiceProvider>> listProviders({String? category, String? search});
  Future<ServiceProvider> getProvider(String id);
  Future<List<Service>> listServices(String providerId);
  Future<List<TimeSlot>> listSlots(String providerId, DateTime date);
}

abstract class BookingRepository {
  Future<List<Booking>> myBookings();
  Future<Booking> createBooking(BookingInput input);
  Future<void> cancelBooking(String id);
}

/// Provider categories surfaced in the UI. `all` is a virtual filter.
class ProviderCategory {
  const ProviderCategory(this.id, this.nameKey, {this.icon});
  final String id;
  final String nameKey;
  final String? icon;

  static const List<ProviderCategory> all = [
    ProviderCategory('salon', 'category_salon', icon: '✂'),
    ProviderCategory('dental', 'category_dental', icon: '🦷'),
    ProviderCategory('general', 'category_general', icon: '✚'),
    ProviderCategory('spa', 'category_spa', icon: '✿'),
    ProviderCategory('craftsman', 'category_craftsman', icon: '🔧'),
  ];
}
