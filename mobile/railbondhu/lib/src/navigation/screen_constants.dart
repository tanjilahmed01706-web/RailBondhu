// Route name constants for RailBondhu's navigation layer.
//
// Every screen reachable by a URL is declared here as a constant so call
// sites never hand-concatenate paths. Identity-bearing screens expose a
// builder function that embeds the id in the path (deep-linkable, survives
// cold start and state restoration) rather than smuggling it through
// `state.extra`.
//
// Identity is always in the path; query params carry optional view state
// (search term, active tab, scroll position). `state.extra` is only ever an
// optional pre-fetch optimisation — every screen renders correctly with
// `extra == null`.
library railbondhu.navigation.screen_constants;

abstract final class AppRoutes {
  AppRoutes._();

  // ── Public / auth flows ─────────────────────────────────────────────
  static const splash = '/splash';
  static const onboarding = '/onboarding';

  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const loggedOut = '/logged-out';

  // ── Core app ────────────────────────────────────────────────────────
  static const home = '/home';
  static const search = '/search';
  static const saved = '/saved';
  static const settings = '/settings';
  static const admin = '/admin';

  // ── Identity screens (id in path) ───────────────────────────────────
  static String train(String id) => '/train/$id';
  static String station(String id) => '/station/$id';
  static String map(String trainId) => '/map/$trainId';

  /// Opt-in live location sharing session for a train (id in path).
  static String trackingSession(String trainId) => '/train/$trainId/tracking';

  // ── Profile flows ───────────────────────────────────────────────────
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const security = '/security';

  /// The 404 / unmatched route target.
  static const notFound = '/404';
}
