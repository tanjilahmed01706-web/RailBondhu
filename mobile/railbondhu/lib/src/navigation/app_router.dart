// RailBondhu's single GoRouter.
//
// Exactly one GoRouter for the whole app, built here in lib/src/navigation/
// and wired once via MaterialApp.router in main.dart. Every screen is
// reachable by a URL; identity (train/station/map ids) lives in path params,
// never in state.extra, so a cold-start deep link fully rebuilds the screen.
//
// Guards are pure redirect functions driven by a refreshListenable that
// bridges the Riverpod auth/onboarding provider. Tab branch state (selected
// tab, scroll position, pushed detail) is preserved by
// StatefulShellRoute.indexedStack.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'nav_provider.dart';
import 'screen_constants.dart';
import '../design/theme.dart';
import '../design/components.dart';

// Import actual screen implementations.
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/home_screen.dart';
import '../screens/search_screen.dart';
import '../screens/train_details_screen.dart';
import '../screens/station_screen.dart';
import '../screens/live_map_screen.dart';
import '../screens/saved_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/admin_screen.dart';

/// Builds the single [GoRouter]. Guards watch live Riverpod state through
/// [ref], and the redirect is re-run whenever the auth/onboarding provider
/// fires via [refresh].
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);

  // Re-run the redirect guard whenever auth/onboarding state changes.
  ref.listen(authNotifierProvider, (_, __) => refresh.value++);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    debugLogDiagnostics: false,
    redirect: (context, state) =>
        _appRedirect(ref.read(authNotifierProvider), state),
    errorBuilder: (context, state) => const _NotFoundScreen(),
    routes: _routes,
  );
});

/// The assembled route table. Feature screens register their GoRoute here.
final List<RouteBase> _routes = [
  // ── Shell branch: the four persistent tabs. StatefulShellRoute preserves
  // each branch's stack and state (scroll position, pushed detail) across
  // tab switches. ──────────────────────────────────────────────────────
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        AppShell(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.search,
            builder: (context, state) => const SearchScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.saved,
            builder: (context, state) => const SavedScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  ),

  // ── Public / auth flows (standalone, replace the stack) ─────────────
  GoRoute(path: AppRoutes.splash, builder: (c, s) => const SplashScreen()),
  GoRoute(
    path: AppRoutes.onboarding,
    builder: (c, s) => const OnboardingScreen(),
  ),
  GoRoute(path: AppRoutes.login, builder: (c, s) => const LoginScreen()),
  GoRoute(path: AppRoutes.register, builder: (c, s) => const RegisterScreen()),
  GoRoute(
    path: AppRoutes.forgotPassword,
    builder: (c, s) => const ForgotPasswordScreen(),
  ),
  GoRoute(
    path: AppRoutes.verifyEmail,
    builder: (c, s) => const VerifyEmailScreen(),
  ),
  GoRoute(
    path: AppRoutes.loggedOut,
    builder: (c, s) => const LoggedOutScreen(),
  ),

  // ── Identity screens — id is in the path, deep-linkable ─────────────
  GoRoute(
    path: AppRoutes.train(':id'),
    builder: (context, state) {
      final trainId = state.pathParameters['id']!;
      return TrainDetailsScreen(trainId: trainId);
    },
  ),
  GoRoute(
    path: AppRoutes.station(':id'),
    builder: (context, state) {
      final stationId = state.pathParameters['id']!;
      return StationScreen(stationId: stationId);
    },
  ),
  GoRoute(
    path: AppRoutes.map(':trainId'),
    builder: (context, state) {
      final trainId = state.pathParameters['trainId']!;
      return LiveMapScreen(trainId: trainId);
    },
  ),
  GoRoute(
    path: AppRoutes.trackingSession(':id'),
    builder: (context, state) => const Scaffold(
      body: Center(child: Text('Tracking Session Screen - TODO')),
    ),
  ),

  // ── Profile flows ───────────────────────────────────────────────────
  GoRoute(path: AppRoutes.profile, builder: (c, s) => const ProfileScreen()),
  GoRoute(
    path: AppRoutes.editProfile,
    builder: (c, s) => const EditProfileScreen(),
  ),
  GoRoute(path: AppRoutes.security, builder: (c, s) => const SecurityScreen()),

  // ── Admin ───────────────────────────────────────────────────────────
  GoRoute(path: AppRoutes.admin, builder: (c, s) => const AdminScreen()),

  // ── 404 catch-all (unmatched deep link) ─────────────────────────────
  GoRoute(path: AppRoutes.notFound, builder: (c, s) => const _NotFoundScreen()),
];

/// Pure redirect guard. Returns a location to redirect to, or `null` to
/// allow the requested location. No I/O, no navigation calls, no side
/// effects — it runs on every navigation and may run repeatedly.
String? _appRedirect(AuthState auth, GoRouterState state) {
  final loc = state.matchedLocation;

  final goingToSplash = loc == AppRoutes.splash;
  final goingToOnboarding = loc == AppRoutes.onboarding;
  final goingToAuth = _authRoutes.contains(loc);

  return switch (auth) {
    // Auth still resolving — let the splash render, guard re-runs when known.
    AuthUnknown() => null,

    // Signed out: only auth/splash/onboarding screens are allowed.
    AuthSignedOut() =>
      goingToSplash || goingToOnboarding || goingToAuth
          ? null
          : AppRoutes.login,

    // Not yet onboarded: only onboarding is allowed.
    AuthSignedIn(onboarded: false) =>
      goingToOnboarding ? null : AppRoutes.onboarding,

    // Signed in + onboarded: bounce away from auth-only screens, allow
    // everything else (including the guard's own targets).
    AuthSignedIn(onboarded: true) => goingToAuth ? AppRoutes.home : null,
  };
}

/// Routes that are always reachable without a session.
List<String> get _authRoutes => <String>[
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
  AppRoutes.verifyEmail,
  AppRoutes.loggedOut,
];

/// Shared chrome with a bottom nav for the four tab branches. Branch state
/// (selected tab, scroll position, pushed detail) survives tab switches via
/// StatefulShellRoute.indexedStack.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: (index) => widget.navigationShell.goBranch(
          index,
          // Tapping the active tab returns it to its branch root.
          initialLocation: index == widget.navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// ── Auth flow placeholder screens ───────────────────────────────────────
// These screens exist for the router but are not yet implemented.
// They render a simple branded placeholder until full implementation.

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) => const _AuthScreen(title: 'Login');
}

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});
  @override
  Widget build(BuildContext context) => const _AuthScreen(title: 'Register');
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _AuthScreen(title: 'Forgot password');
}

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _AuthScreen(title: 'Verify email');
}

class LoggedOutScreen extends StatelessWidget {
  const LoggedOutScreen({super.key});
  @override
  Widget build(BuildContext context) => const _AuthScreen(title: 'Logged out');
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => const _BrandScreen(title: 'Profile');
}

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const _BrandScreen(title: 'Edit profile');
}

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});
  @override
  Widget build(BuildContext context) => const _BrandScreen(title: 'Security');
}

// ── 404 screen ───────────────────────────────────────────────────────────

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: const Center(child: Icon(Icons.error_outline)),
    );
  }
}

// ── Helper placeholder screens ───────────────────────────────────────────

class _AuthScreen extends StatelessWidget {
  const _AuthScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
      ),
    );
  }
}

class _BrandScreen extends StatelessWidget {
  const _BrandScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
      ),
    );
  }
}
