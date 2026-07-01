import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'i18n/strings.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/booking/booking_confirm_screen.dart';
import '../features/booking/booking_screen.dart';
import '../features/bookings/bookings_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/provider/provider_details_screen.dart';
import '../features/splash/splash_screen.dart';
import '../providers/providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthListenable(ref),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final seen = ref.read(onboardingSeenProvider);
      final authed = ref.read(authProvider).user != null;

      // Splash does its own routing.
      if (loc == '/') return null;
      if (!seen && loc != '/onboarding') return '/onboarding';
      if (loc == '/onboarding' && seen) {
        return authed ? '/home' : '/login';
      }

      // Account-gated routes require auth.
      const authedRoutes = ['/bookings', '/favorites', '/profile', '/booking'];
      final needsAuth = authedRoutes.any((r) => loc.startsWith(r));
      if (needsAuth && !authed) return '/login';

      // Avoid loops when already authed and on auth screens.
      if (authed && (loc == '/login' || loc == '/register')) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => _RootShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/bookings',
            builder: (context, state) => const BookingsScreen(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritesScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/provider/:id',
        builder: (context, state) => ProviderDetailsScreen(
          providerId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/booking/:providerId',
        builder: (context, state) => BookingScreen(
          providerId: state.pathParameters['providerId']!,
        ),
      ),
      GoRoute(
        path: '/booking/confirm',
        builder: (context, state) => const BookingConfirmScreen(),
      ),
    ],
  );
});

class _AuthListenable extends ChangeNotifier {
  _AuthListenable(Ref ref) {
    _sub = ref.listen(authProvider, (_, __) => notifyListeners());
  }
  late final ProviderSubscription _sub;
  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

class _RootShell extends ConsumerWidget {
  const _RootShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context).t;
    final location = GoRouterState.of(context).matchedLocation;
    final index = switch (location) {
      '/home' => 0,
      '/bookings' => 1,
      '/favorites' => 2,
      '/profile' => 3,
      _ => 0,
    };
    return Scaffold(
      body: SafeArea(top: false, child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go('/home');
            case 1:
              context.go('/bookings');
            case 2:
              context.go('/favorites');
            case 3:
              context.go('/profile');
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: t('home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_today_outlined),
            selectedIcon: const Icon(Icons.calendar_today_rounded),
            label: t('my_bookings'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline_rounded),
            selectedIcon: const Icon(Icons.favorite_rounded),
            label: t('favorites'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: t('profile'),
          ),
        ],
      ),
    );
  }
}
