// Supabase client singleton and generated-type stub.
//
// Configuration is supplied at compile time so no credential placeholder is
// shipped in source:
// flutter run --dart-define=SUPABASE_URL=https://project.supabase.co \
//   --dart-define=SUPABASE_ANON_KEY=your-public-anon-key

import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseKeyPlaceholder = 'VITE_SUPABASE_ANON_KEY_PLACEHOLDER';

/// Immutable Supabase connection configuration.
final class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.anonKey});

  /// Reads `SUPABASE_URL` and `SUPABASE_ANON_KEY` compile-time definitions.
  const SupabaseConfig.fromEnvironment()
    : url = const String.fromEnvironment('SUPABASE_URL'),
      anonKey = const String.fromEnvironment('SUPABASE_ANON_KEY');

  final String url;
  final String anonKey;

  /// Whether the values are safe to pass to Supabase initialization.
  bool get isConfigured {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        anonKey.isNotEmpty &&
        anonKey != _supabaseKeyPlaceholder;
  }
}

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

  /// Initializes Supabase once before repositories are used.
  static Future<void> initialize([
    SupabaseConfig config = const SupabaseConfig.fromEnvironment(),
  ]) async {
    if (!config.isConfigured) {
      throw const FormatException(
        'Set SUPABASE_URL and SUPABASE_ANON_KEY with --dart-define.',
      );
    }
    await Supabase.initialize(url: config.url, publishableKey: config.anonKey);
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
