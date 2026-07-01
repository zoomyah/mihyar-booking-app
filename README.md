# Mihyar — Service Booking App

<p align="center">
  <em>محيّار — تطبيق هادئ لحجز المواعيد في الصالونات والعيادات ومراكز الخدمة</em>
</p>

[![Flutter](https://img.shields.io/badge/Flutter-3.41.4-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11.1-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.4-4C3FB0?logo=riverpod&logoColor=white)](https://riverpod.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-0F7B5A.svg)](./LICENSE)
[![CI](https://github.com/OWNER/mihyar-booking-app/actions/workflows/ci.yml/badge.svg)](https://github.com/OWNER/mihyar-booking-app/actions)

Mihyar (محيّار) is a calm, offline-first Flutter mobile app for booking service appointments — salons, dental clinics, general practitioners, spas, and home craftsmen. The project is the **third** entry in a CV-strengthening GitHub portfolio and ships with a fully working booking flow, bilingual (Arabic / English) UI with RTL support, Material 3 theming, and a clean repository architecture designed to swap the mock backend for Firebase without touching the UI layer.

> Design language: **Calm Light Material 3** — emerald primary `#0F7B5A`, coral secondary `#E07856`, cream background `#FAF9F6`, rounded 16/24 radii, gentle elevation, and Tajawal (AR) / Manrope (EN) typography.

---

## Features

- **Splash & onboarding** — animated splash, 3-slide onboarding with Trae text-to-image illustrations.
- **Auth (mock)** — login & registration with form validation, Google button placeholder.
- **Home** — search, category chips, featured providers carousel, full providers list with shimmer skeletons.
- **Provider details** — `SliverAppBar` with hero cover, gallery `PageView`, services list, mock reviews, sticky "Book Now".
- **Booking stepper** — 4 steps (service → date via `table_calendar` → time slot grid → summary) with slot-conflict detection.
- **Bookings** — upcoming / past tabs, status badges, cancel-with-confirmation dialog.
- **Favorites** — persisted favorite providers.
- **Profile** — language segmented control (AR/EN), dark mode toggle, offline-mode toggle, logout.
- **Offline-first** — providers and bookings cached in Hive; UI reads cache first, then refreshes.
- **Bilingual i18n** — manual AR/EN string maps with RTL `Directionality` and `LocalizationsDelegates`.
- **Text-to-image** — provider covers, gallery shots, and onboarding illustrations generated via the **Trae text-to-image API** (no local placeholders).

---

## Quick Start

```bash
# 1. Get dependencies
flutter pub get

# 2. Run on Chrome (web) for a quick preview
flutter run -d chrome

# 3. Or run on a connected device / emulator
flutter run

# 4. Run tests
flutter test

# 5. Static analysis
flutter analyze
```

> The Flutter SDK used during development is `3.41.4` (Dart `3.11.1`). Any stable Flutter ≥ 3.x should work.

---

## Project Structure

```
lib/
├── main.dart                  # LocalCache.init() + ProviderScope override
├── app.dart                    # MaterialApp.router, theme, locale, Directionality
├── core/
│   ├── theme/app_theme.dart    # Calm Light Material 3 ColorScheme + widgets
│   ├── i18n/strings.dart       # AppLocale, AR/EN maps, L10n helper
│   └── router.dart             # go_router + auth/onboarding guards + shell
├── domain/
│   ├── models/models.dart      # User, Service, TimeSlot, ServiceProvider, Booking, ...
│   └── repositories.dart       # Abstract Auth/Provider/Booking contracts
├── data/
│   ├── local/local_cache.dart  # Hive-backed cache (providers, bookings, prefs)
│   └── mock/
│       ├── seed.dart           # 8 seed providers, slots, onboarding images, traeImage()
│       └── mock_repositories.dart
├── providers/providers.dart    # Riverpod notifiers: Auth, Providers, Bookings, Locale, ...
├── shared/widgets/
│   ├── widgets.dart            # PrimaryButton, NetImage, ShimmerBox, StatusBadge, ...
│   └── provider_card.dart      # ProviderCard, ServiceTile, MobileFrame
└── features/
    ├── splash/                 # Animated splash + redirect logic
    ├── onboarding/             # 3-slide PageView
    ├── auth/                   # login, register, auth_fields
    ├── home/                   # Home with carousel + provider list
    ├── provider/               # Provider details
    ├── booking/                # 4-step stepper + confirm screen
    ├── bookings/               # Upcoming/past tabs
    ├── favorites/              # Favorited providers
    └── profile/                # Settings + logout
```

---

## Swapping Mock Repositories for Firebase

The UI and state layers depend **only on abstract repository contracts** defined in
[`lib/domain/repositories.dart`](./lib/domain/repositories.dart):

```dart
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
```

To go live with Firebase, implement these contracts and override the providers in
`main.dart` (or `providers.dart`). The existing mock implementations can be deleted.

### Example: `FirebaseAuthRepository`

```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mihyar/domain/models/models.dart';
import 'package:mihyar/domain/repositories.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._db);
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  @override
  Future<User?> currentUser() async {
    final f = _auth.currentUser;
    if (f == null) return null;
    final doc = await _db.collection('users').doc(f.uid).get();
    return User.fromJson(doc.data()!);
  }

  @override
  Future<User> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final doc = await _db.collection('users').doc(cred.user!.uid).get();
    return User.fromJson(doc.data()!);
  }

  @override
  Future<User> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = User(id: cred.user!.uid, name: name, email: email);
    await _db.collection('users').doc(user.id).set(user.toJson());
    return user;
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
```

### Example: `CloudFirestoreProviderRepository`

```dart
class CloudFirestoreProviderRepository implements ProviderRepository {
  CloudFirestoreProviderRepository(this._db);
  final FirebaseFirestore _db;

  @override
  Future<List<ServiceProvider>> listProviders({String? category, String? search}) async {
    var q = _db.collection('providers').orderBy('rating', descending: true);
    if (category != null && category != 'all') {
      q = q.where('categoryId', isEqualTo: category);
    }
    final snap = await q.get();
    return snap.docs.map((d) => ServiceProvider.fromJson(d.data())).toList();
  }

  @override
  Future<ServiceProvider> getProvider(String id) async {
    final doc = await _db.collection('providers').doc(id).get();
    return ServiceProvider.fromJson(doc.data()!);
  }

  @override
  Future<List<Service>> listServices(String providerId) async {
    final snap = await _db.collection('providers')
        .doc(providerId).collection('services').get();
    return snap.docs.map((d) => Service.fromJson(d.data())).toList();
  }

  @override
  Future<List<TimeSlot>> listSlots(String providerId, DateTime date) async {
    // Read existing bookings for the day and derive free slots.
    final dayStart = DateTime(date.year, date.month, date.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final taken = await _db.collection('bookings')
        .where('providerId', isEqualTo: providerId)
        .where('start', isGreaterThanOrEqualTo: dayStart.toIso8601String())
        .where('start', isLessThan: dayEnd.toIso8601String())
        .get();
    final takenStarts = taken.docs
        .map((d) => DateTime.parse((d.data()['start'] as String))).toSet();
    return _buildDaySlots(date).where((s) => !takenStarts.contains(s.start)).toList();
  }

  List<TimeSlot> _buildDaySlots(DateTime date) {
    // 9am–6pm, 30-min slots — replace with your business-hours logic.
    return List.generate(9, (i) {
      final start = DateTime(date.year, date.month, date.day, 10 + i);
      return TimeSlot(id: '${date.toIso8601String()}_$i', start: start, available: true);
    });
  }
}
```

### Proposed Firestore Collections

| Collection | Document ID | Fields |
|---|---|---|
| `users/{uid}` | Firebase Auth UID | `id`, `name`, `email`, `phone`, `photoUrl`, `createdAt` |
| `providers/{id}` | Auto / slug | `id`, `name`, `categoryId`, `rating`, `reviewsCount`, `location`, `coverUrl`, `galleryUrls`, `bio`, `favorite` (uid list) |
| `providers/{id}/services/{sid}` | Auto | `id`, `name`, `durationMin`, `price`, `description` |
| `bookings/{id}` | Auto UUID | `id`, `userId`, `providerId`, `providerName`, `serviceName`, `start`, `total`, `status` (`confirmed`/`completed`/`cancelled`), `createdAt` |

### Security Rules Sketch

```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {

    // Users can read any profile, but only write their own.
    match /users/{uid} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == uid;
    }

    // Providers are world-readable; writes are admin-only.
    match /providers/{id} {
      allow read: if true;
      allow write: if false; // via Admin SDK only
      match /services/{sid} { allow read: if true; allow write: if false; }
    }

    // Bookings are private to the owning user.
    match /bookings/{id} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth != null && resource.data.userId == request.auth.uid;
    }
  }
}
```

### Wiring it up

```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocalCache.init();

  runApp(ProviderScope(
    overrides: [
      localCacheProvider.overrideWithValue(LocalCache()),
      authRepositoryProvider.overrideWithValue(
        FirebaseAuthRepository(FirebaseAuth.instance, FirebaseFirestore.instance),
      ),
      providerRepositoryProvider.overrideWithValue(
        CloudFirestoreProviderRepository(FirebaseFirestore.instance),
      ),
      bookingRepositoryProvider.overrideWithValue(
        CloudFirestoreBookingRepository(FirebaseFirestore.instance),
      ),
    ],
    child: const MihyarApp(),
  ));
}
```

---

## Roadmap

- [ ] Firebase Auth + Firestore integration (see section above)
- [ ] Push notifications for booking reminders
- [ ] Online payments (Stripe / HyperPay)
- [ ] Provider-side dashboard (separate app)
- [ ] Real-time slot availability via Firestore listeners
- [ ] Localization expansion (FR, TR)
- [ ] Lottie / Rive micro-animations
- [ ] Golden tests for the booking stepper

---

## License

Released under the [MIT License](./LICENSE).
