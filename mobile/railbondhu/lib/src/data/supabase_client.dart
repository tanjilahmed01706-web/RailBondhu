// Supabase client singleton and generated-type stub.
//
// Configure the two placeholder constants below with your Supabase project
// credentials, then call [SupabaseConnector.initialize] before any repository
// is used (typically in `main()`).

import 'package:supabase_flutter/supabase_flutter.dart';

// ┌─────────────────────────────────────────────────────────────────────┐
// │ CONFIGURE THESE                                                     │
// └─────────────────────────────────────────────────────────────────────┘
/// Supabase project URL (env: VITE_SUPABASE_URL).
const String kSupabaseUrl = 'https://wphpwrmonefzixozpppq.supabase.co';

/// Supabase anon/public key (env: VITE_SUPABASE_ANON_KEY).
///
/// Replace with the real anon key from your Supabase project settings. This
/// is a client-side public key and is safe to ship in the app bundle.
const String kSupabaseAnonKey = 'VITE_SUPABASE_ANON_KEY_PLACEHOLDER';

/// Singleton access to the initialized Supabase client.
///
/// Repositories are constructed with this client injected so the data layer
/// depends on an abstraction seam and can be faked in tests.
class SupabaseConnector {
  SupabaseConnector._internal();
  static final SupabaseConnector _instance = SupabaseConnector._internal();
  factory SupabaseConnector() => _instance;

  /// The underlying Supabase client. Must not be used before [initialize].
  SupabaseClient get client => Supabase.instance.client;

  /// Initializes the Supabase Flutter client.
  ///
  /// Call once in `main()` before `runApp`.
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: kSupabaseUrl,
      publishableKey: kSupabaseAnonKey,
    );
  }
}

/// Stub for Supabase Database type generation.
///
/// Replace this file's [Database] class with generated types by running:
///
/// ```sh
/// supabase gen types dart --project-id wphpwrmonefzixozpppq \
///   --schema public > lib/src/data/database.g.dart
/// ```
///
/// Until then, repositories query tables by name via [Database.table] and map
/// rows to the domain models in [models.dart] manually.
class Database {
  Database._();

  // Public schema tables (supabase/migrations/001_initial_schema.sql,
  // 002_auth_profiles.sql, 003_crowdsourced_tracking.sql)
  static const String stations = 'stations';
  static const String trains = 'trains';
  static const String trainStops = 'train_stops';
  static const String livePositions = 'live_positions';
  static const String savedJourneys = 'saved_journeys';
  static const String trackingSessions = 'tracking_sessions';
  static const String gpsReports = 'gps_reports';
  static const String profiles = 'profiles';
  static const String adminAuditLog = 'admin_audit_log';

  /// View that folds a train's next stop and live info together.
  static const String trainsWithStops = 'trains_with_stops';

  /// Column name constants used across queries.
  static const String id = 'id';
  static const String trainId = 'train_id';
  static const String stationId = 'station_id';
  static const String userId = 'user_id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
}
