import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/i18n/strings.dart';
import '../data/local/local_cache.dart';
import '../data/mock/mock_repositories.dart';
import '../domain/models/models.dart';
import '../domain/repositories.dart';

// ---------------------------------------------------------------------------
// Singletons
// ---------------------------------------------------------------------------
final localCacheProvider = Provider<LocalCache>((ref) {
  throw UnimplementedError('LocalCache must be overridden in main.dart');
});

final authRepositoryProvider = Provider<AuthRepository>(
    (ref) => MockAuthRepository());
final providerRepositoryProvider = Provider<ProviderRepository>(
    (ref) => MockProviderRepository());
final bookingRepositoryProvider = Provider<BookingRepository>(
    (ref) => MockBookingRepository());

// ---------------------------------------------------------------------------
// UI preferences (locale, theme, connectivity)
// ---------------------------------------------------------------------------
class LocaleNotifier extends StateNotifier<AppLocale> {
  LocaleNotifier(this._cache) : super(_load(_cache)) {
    state = _load(_cache);
  }
  final LocalCache _cache;

  static AppLocale _load(LocalCache cache) {
    final code = cache.getString('locale') ?? 'ar';
    return code == 'en' ? AppLocale.en : AppLocale.ar;
  }

  Future<void> toggle() async {
    final next = state.code == 'ar' ? AppLocale.en : AppLocale.ar;
    await _cache.setString('locale', next.code);
    state = next;
  }

  Future<void> set(AppLocale locale) async {
    await _cache.setString('locale', locale.code);
    state = locale;
  }
}

final localeProvider =
    StateNotifierProvider<LocaleNotifier, AppLocale>((ref) {
  return LocaleNotifier(ref.watch(localCacheProvider));
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._cache) : super(ThemeMode.light) {
    state = _cache.getBool('darkMode', fallback: false)
        ? ThemeMode.dark
        : ThemeMode.light;
  }
  final LocalCache _cache;

  Future<void> set(bool dark) async {
    await _cache.setBool('darkMode', dark);
    state = dark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await set(next == ThemeMode.dark);
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(localCacheProvider));
});

class ConnectivityNotifier extends StateNotifier<bool> {
  ConnectivityNotifier(this._cache) : super(true) {
    state = _cache.getBool('offlineMode', fallback: false) ? false : true;
  }
  final LocalCache _cache;

  Future<void> set(bool online) async {
    await _cache.setBool('offlineMode', !online);
    state = online;
  }
}

/// True when the app considers itself online. Toggleable from Profile.
final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, bool>((ref) {
  return ConnectivityNotifier(ref.watch(localCacheProvider));
});

// ---------------------------------------------------------------------------
// Onboarding / session flags
// ---------------------------------------------------------------------------
final onboardingSeenProvider = Provider<bool>((ref) {
  final cache = ref.watch(localCacheProvider);
  return cache.getBool('onboardingSeen', fallback: false);
});

// ---------------------------------------------------------------------------
// Auth
// ---------------------------------------------------------------------------
class AuthState {
  const AuthState({this.user, this.loading = false});
  final User? user;
  final bool loading;
  AuthState copyWith({User? user, bool? loading}) =>
      AuthState(user: user ?? this.user, loading: loading ?? this.loading);
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repo) : super(const AuthState()) {
    _bootstrap();
  }
  final AuthRepository _repo;

  Future<void> _bootstrap() async {
    final u = await _repo.currentUser();
    state = AuthState(user: u);
  }

  Future<void> signIn(String email, String password) async {
    state = state.copyWith(loading: true);
    try {
      final u = await _repo.signIn(email, password);
      state = AuthState(user: u);
    } on Exception {
      state = state.copyWith(loading: false);
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(loading: true);
    try {
      final u = await _repo.register(name, email, password);
      state = AuthState(user: u);
    } on Exception {
      state = state.copyWith(loading: false);
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

// ---------------------------------------------------------------------------
// Providers list (offline-first: cache then refresh)
// ---------------------------------------------------------------------------
class ProvidersNotifier extends StateNotifier<AsyncValue<List<ServiceProvider>>> {
  ProvidersNotifier(this._repo, this._cache, this._online)
      : super(const AsyncValue.loading()) {
    _init();
  }
  final ProviderRepository _repo;
  final LocalCache _cache;
  final bool _online;

  Future<void> _init() async {
    // Show cache immediately if present.
    final cached = _cache.getCachedProviders();
    if (cached != null && cached.isNotEmpty) {
      state = AsyncValue.data(cached);
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (!_online) {
      final cached = _cache.getCachedProviders();
      if (cached != null && cached.isNotEmpty) {
        state = AsyncValue.data(cached);
      }
      return;
    }
    try {
      final list = await _repo.listProviders();
      await _cache.cacheProviders(list);
      state = AsyncValue.data(list);
    } on Exception catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> applyFilter({String? category, String? search}) async {
    if (!_online) {
      final cached = _cache.getCachedProviders();
      if (cached == null) return;
      final filtered = _filter(cached, category, search);
      state = AsyncValue.data(filtered);
      return;
    }
    try {
      final list = await _repo.listProviders(category: category, search: search);
      state = AsyncValue.data(list);
    } on Exception catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  List<ServiceProvider> _filter(
      List<ServiceProvider> src, String? category, String? search) {
    var list = src;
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

  void toggleFavorite(String id) {
    if (_repo is MockProviderRepository) {
      (_repo as MockProviderRepository).toggleFavorite(id);
    }
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = current
        .map((p) => p.id == id ? p.copyWith(favorite: !p.favorite) : p)
        .toList();
    state = AsyncValue.data(updated);
  }
}

final providersProvider =
    StateNotifierProvider<ProvidersNotifier, AsyncValue<List<ServiceProvider>>>(
        (ref) {
  return ProvidersNotifier(
    ref.watch(providerRepositoryProvider),
    ref.watch(localCacheProvider),
    ref.watch(connectivityProvider),
  );
});

final favoritesProvider = Provider<AsyncValue<List<ServiceProvider>>>((ref) {
  final async = ref.watch(providersProvider);
  return async.whenData((list) => list.where((p) => p.favorite).toList());
});

final providerDetailsProvider =
    FutureProvider.family<ServiceProvider, String>((ref, id) async {
  final repo = ref.watch(providerRepositoryProvider);
  return repo.getProvider(id);
});

final providerServicesProvider =
    FutureProvider.family<List<Service>, String>((ref, id) async {
  final repo = ref.watch(providerRepositoryProvider);
  return repo.listServices(id);
});

final slotsProvider = FutureProvider.family<List<TimeSlot>,
    ({String providerId, DateTime date})>((ref, key) async {
  final repo = ref.watch(providerRepositoryProvider);
  return repo.listSlots(key.providerId, key.date);
});

// ---------------------------------------------------------------------------
// Bookings (offline-first)
// ---------------------------------------------------------------------------
class BookingsNotifier extends StateNotifier<AsyncValue<List<Booking>>> {
  BookingsNotifier(this._repo, this._cache, this._online)
      : super(const AsyncValue.loading()) {
    _init();
  }
  final BookingRepository _repo;
  final LocalCache _cache;
  final bool _online;

  Future<void> _init() async {
    final cached = _cache.getCachedBookings();
    if (cached != null) {
      state = AsyncValue.data(cached);
    }
    await refresh();
  }

  Future<void> refresh() async {
    if (!_online) {
      final cached = _cache.getCachedBookings();
      state = cached == null
          ? const AsyncValue.data([])
          : AsyncValue.data(cached);
      return;
    }
    try {
      final list = await _repo.myBookings();
      await _cache.cacheBookings(list);
      state = AsyncValue.data(list);
    } on Exception catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<Booking> create(BookingInput input) async {
    final booking = await _repo.createBooking(input);
    final List<Booking> list = [...state.valueOrNull ?? [], booking];
    await _cache.cacheBookings(list);
    state = AsyncValue.data(list);
    return booking;
  }

  Future<void> cancel(String id) async {
    await _repo.cancelBooking(id);
    final list = state.valueOrNull ?? [];
    final updated =
        list.map((b) => b.id == id ? b.copyWith(status: BookingStatus.cancelled) : b).toList();
    await _cache.cacheBookings(updated);
    state = AsyncValue.data(updated);
  }
}

final myBookingsProvider =
    StateNotifierProvider<BookingsNotifier, AsyncValue<List<Booking>>>((ref) {
  return BookingsNotifier(
    ref.watch(bookingRepositoryProvider),
    ref.watch(localCacheProvider),
    ref.watch(connectivityProvider),
  );
});
