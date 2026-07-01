import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/models/models.dart';

/// Offline-first local cache backed by Hive. Stores the last fetched providers
/// list and the user's bookings so the app works without a connection.
class LocalCache {
  LocalCache._();

  static const _providersKey = 'providers_cache';
  static const _bookingsKey = 'bookings_cache';

  late Box<String> _dataBox;
  late Box<dynamic> _prefsBox;

  static Future<LocalCache> init() async {
    await Hive.initFlutter();
    final cache = LocalCache._();
    cache._dataBox = await Hive.openBox<String>('mihyar_data');
    cache._prefsBox = await Hive.openBox<dynamic>('mihyar_prefs');
    return cache;
  }

  // --- Providers cache ---
  Future<void> cacheProviders(List<ServiceProvider> providers) async {
    try {
      final json = jsonEncode(providers.map((p) => p.toJson()).toList());
      await _dataBox.put(_providersKey, json);
    } on Exception {
      // Swallow cache write errors — cache is best-effort.
    }
  }

  List<ServiceProvider>? getCachedProviders() {
    final raw = _dataBox.get(_providersKey);
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .cast<Map<String, dynamic>>()
          .map(ServiceProvider.fromJson)
          .toList();
    } on Exception {
      return null;
    }
  }

  // --- Bookings cache (persisted offline) ---
  Future<void> cacheBookings(List<Booking> bookings) async {
    try {
      final encoded = jsonEncode(bookings.map((b) => b.toJson()).toList());
      await _dataBox.put(_bookingsKey, encoded);
    } on Exception {
      // best-effort
    }
  }

  List<Booking>? getCachedBookings() {
    final raw = _dataBox.get(_bookingsKey);
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.cast<Map<String, dynamic>>().map(Booking.fromJson).toList();
    } on Exception {
      return null;
    }
  }

  // --- Simple key/value prefs ---
  Future<void> setBool(String key, bool value) => _prefsBox.put(key, value);

  bool getBool(String key, {bool fallback = false}) =>
      (_prefsBox.get(key) as bool?) ?? fallback;

  Future<void> setString(String key, String value) =>
      _prefsBox.put(key, value);

  String? getString(String key) => _prefsBox.get(key) as String?;

  Future<void> remove(String key) => _prefsBox.delete(key);
}
