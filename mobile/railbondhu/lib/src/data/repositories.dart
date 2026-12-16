// Data-layer repositories for RailBondhu.
//
// Each repository is an abstract interface with a single Supabase-backed
// implementation. Every method returns a sealed [Result<T, Failure>] and
// never throws — failures are mapped from Supabase/PostgREST errors in
// [_mapFailure].
//
// Dependencies are injected through constructors and exposed to the rest of
// the app via Riverpod [Provider]s (the composition root overrides these for
// tests).

import 'dart:async';
import 'dart:io';

import 'package:riverpod/riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'failures.dart';
import 'models.dart';
import 'supabase_client.dart';
import '../navigation/nav_provider.dart';

// ┌─────────────────────────────────────────────────────────────────────┐
// │ Abstract repository interfaces                                      │
// └─────────────────────────────────────────────────────────────────────┘

abstract class TrainRepository {
  Future<Result<List<Train>, Failure>> searchTrains({
    String? fromStationId,
    String? toStationId,
    String? category,
  });

  Future<Result<Train, Failure>> getTrain(String id);

  Future<Result<List<TrainStop>, Failure>> getTrainStops(String trainId);
}

abstract class StationRepository {
  Future<Result<List<Station>, Failure>> searchStations(String query);

  Future<Result<Station, Failure>> getStation(String id);

  Future<Result<List<Train>, Failure>> getStationTrains(String stationId);
}

abstract class LivePositionRepository {
  Future<Result<LivePosition, Failure>> getLivePosition(String trainId);

  Stream<Result<List<LivePosition>, Failure>> streamLivePositions();
}

abstract class SavedJourneyRepository {
  Future<Result<List<SavedJourney>, Failure>> list(String userId);

  Future<Result<SavedJourney, Failure>> save(SavedJourney journey);

  Future<Result<void, Failure>> remove(String id);
}

abstract class GpsReportRepository {
  Future<Result<GpsReport, Failure>> submitReport(GpsReport report);
}

abstract class TrackingSessionRepository {
  /// Create a new tracking session.
  Future<Result<TrackingSession, Failure>> createSession(
    TrackingSession session,
  );

  /// Stop an active tracking session.
  Future<Result<void, Failure>> stopSession(String id);

  /// Get a tracking session by ID.
  Future<Result<TrackingSession, Failure>> getSession(String id);

  /// Stream tracking session updates (realtime).
  Stream<Result<TrackingSession, Failure>> streamSession(String id);
}

abstract class AuthRepository {
  /// Current authenticated user, or null if not signed in.
  User? get currentUser;

  /// Stream of auth state changes.
  Stream<User?> get authStateChanges;

  /// Sign in with email and password.
  Future<Result<User, Failure>> signInWithPassword({
    required String email,
    required String password,
  });

  /// Register a new account with email and password.
  Future<Result<User, Failure>> signUpWithPassword({
    required String email,
    required String password,
  });

  /// Send a password reset email.
  Future<Result<void, Failure>> resetPassword(String email);

  /// Sign out.
  Future<Result<void, Failure>> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._supabase);

  final SupabaseConnector _supabase;

  @override
  User? get currentUser => _supabase.client.auth.currentUser;

  @override
  Stream<User?> get authStateChanges =>
      _supabase.client.auth.onAuthStateChange.map((_) => currentUser);

  @override
  Future<Result<User, Failure>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return const Err<User, Failure>(
          AuthFailure(
            code: 'auth_error',
            message: 'Sign in failed — no user returned',
          ),
        );
      }
      return Ok<User, Failure>(user);
    } on Exception catch (error, stack) {
      return Err<User, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<User, Failure>> signUpWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.client.auth.signUp(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return const Err<User, Failure>(
          AuthFailure(
            code: 'auth_error',
            message: 'Sign up failed — no user returned',
          ),
        );
      }
      return Ok<User, Failure>(user);
    } on Exception catch (error, stack) {
      return Err<User, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<void, Failure>> resetPassword(String email) async {
    try {
      await _supabase.client.auth.resetPasswordForEmail(email);
      return const Ok<void, Failure>(null);
    } on Exception catch (error, stack) {
      return Err<void, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<void, Failure>> signOut() async {
    try {
      await _supabase.client.auth.signOut();
      return const Ok<void, Failure>(null);
    } on Exception catch (error, stack) {
      return Err<void, Failure>(_mapFailure(error, stack));
    }
  }
}

// ┌─────────────────────────────────────────────────────────────────────┐
// │ Supabase-backed implementations                                     │
// └─────────────────────────────────────────────────────────────────────┘

class SupabaseTrainRepository implements TrainRepository {
  SupabaseTrainRepository(this._supabase);

  final SupabaseConnector _supabase;

  @override
  Future<Result<List<Train>, Failure>> searchTrains({
    String? fromStationId,
    String? toStationId,
    String? category,
  }) async {
    try {
      var query = _supabase.client.from(Database.trains).select();
      if (fromStationId != null) {
        query = query.eq('from_station_id', fromStationId);
      }
      if (toStationId != null) {
        query = query.eq('to_station_id', toStationId);
      }
      if (category != null) {
        query = query.eq('category', category);
      }
      final rows = await query;
      return Ok<List<Train>, Failure>(
        rows.map<Train>((e) => _trainFromMap(e)).toList(),
      );
    } on Exception catch (error, stack) {
      return Err<List<Train>, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<Train, Failure>> getTrain(String id) async {
    try {
      final row = await _supabase.client
          .from(Database.trains)
          .select()
          .eq(Database.id, id)
          .single();
      return Ok<Train, Failure>(_trainFromMap(row));
    } on Exception catch (error, stack) {
      return Err<Train, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<List<TrainStop>, Failure>> getTrainStops(String trainId) async {
    try {
      final rows = await _supabase.client
          .from(Database.trainStops)
          .select()
          .eq(Database.trainId, trainId)
          .order('sequence_order');
      return Ok<List<TrainStop>, Failure>(
        rows.map<TrainStop>((e) => _trainStopFromMap(e)).toList(),
      );
    } on Exception catch (error, stack) {
      return Err<List<TrainStop>, Failure>(_mapFailure(error, stack));
    }
  }
}

class SupabaseStationRepository implements StationRepository {
  SupabaseStationRepository(this._supabase);

  final SupabaseConnector _supabase;

  @override
  Future<Result<List<Station>, Failure>> searchStations(String query) async {
    try {
      final rows = await _supabase.client
          .from(Database.stations)
          .select()
          .ilike('name_en', '%$query%');
      return Ok<List<Station>, Failure>(
        rows.map<Station>((e) => _stationFromMap(e)).toList(),
      );
    } on Exception catch (error, stack) {
      return Err<List<Station>, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<Station, Failure>> getStation(String id) async {
    try {
      final row = await _supabase.client
          .from(Database.stations)
          .select()
          .eq(Database.id, id)
          .single();
      return Ok<Station, Failure>(_stationFromMap(row));
    } on Exception catch (error, stack) {
      return Err<Station, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<List<Train>, Failure>> getStationTrains(
    String stationId,
  ) async {
    try {
      final rows = await _supabase.client
          .from(Database.trains)
          .select()
          .or('from_station_id.eq.$stationId,to_station_id.eq.$stationId');
      return Ok<List<Train>, Failure>(
        rows.map<Train>((e) => _trainFromMap(e)).toList(),
      );
    } on Exception catch (error, stack) {
      return Err<List<Train>, Failure>(_mapFailure(error, stack));
    }
  }
}

class SupabaseLivePositionRepository implements LivePositionRepository {
  SupabaseLivePositionRepository(this._supabase);

  final SupabaseConnector _supabase;

  @override
  Future<Result<LivePosition, Failure>> getLivePosition(String trainId) async {
    try {
      final row = await _supabase.client
          .from(Database.livePositions)
          .select()
          .eq(Database.trainId, trainId)
          .order('updated_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (row == null) {
        return const Err<LivePosition, Failure>(NotFoundFailure());
      }
      return Ok<LivePosition, Failure>(_livePositionFromMap(row));
    } on Exception catch (error, stack) {
      return Err<LivePosition, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Stream<Result<List<LivePosition>, Failure>> streamLivePositions() {
    final controller = StreamController<Result<List<LivePosition>, Failure>>();

    Future<void> refresh() async {
      final result = await _fetchAll();
      if (!controller.isClosed) {
        controller.add(result);
      }
    }

    final channel = _supabase.client.channel('live_positions');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: Database.livePositions,
      callback: (_) => unawaited(refresh()),
    );
    channel.subscribe((status, error) {
      if (status != RealtimeSubscribeStatus.subscribed) {
        if (!controller.isClosed) {
          controller.add(
            Err<List<LivePosition>, Failure>(
              ServerFailure(cause: error, stackTrace: StackTrace.current),
            ),
          );
        }
      } else {
        unawaited(refresh());
      }
    });

    // Emit the current snapshot immediately on subscription.
    unawaited(refresh());

    controller.onCancel = () {
      _supabase.client.removeChannel(channel);
    };

    return controller.stream;
  }

  Future<Result<List<LivePosition>, Failure>> _fetchAll() async {
    try {
      final rows = await _supabase.client
          .from(Database.livePositions)
          .select()
          .order('updated_at', ascending: false);
      return Ok<List<LivePosition>, Failure>(
        rows.map<LivePosition>((e) => _livePositionFromMap(e)).toList(),
      );
    } on Exception catch (error, stack) {
      return Err<List<LivePosition>, Failure>(_mapFailure(error, stack));
    }
  }
}

class SupabaseSavedJourneyRepository implements SavedJourneyRepository {
  SupabaseSavedJourneyRepository(this._supabase);

  final SupabaseConnector _supabase;

  @override
  Future<Result<List<SavedJourney>, Failure>> list(String userId) async {
    try {
      final rows = await _supabase.client
          .from(Database.savedJourneys)
          .select()
          .eq(Database.userId, userId)
          .order('created_at', ascending: false);
      return Ok<List<SavedJourney>, Failure>(
        rows.map<SavedJourney>((e) => _savedJourneyFromMap(e)).toList(),
      );
    } on Exception catch (error, stack) {
      return Err<List<SavedJourney>, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<SavedJourney, Failure>> save(SavedJourney journey) async {
    try {
      final row = await _supabase.client
          .from(Database.savedJourneys)
          .insert(_savedJourneyToMap(journey))
          .select()
          .single();
      return Ok<SavedJourney, Failure>(_savedJourneyFromMap(row));
    } on Exception catch (error, stack) {
      return Err<SavedJourney, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<void, Failure>> remove(String id) async {
    try {
      await _supabase.client
          .from(Database.savedJourneys)
          .delete()
          .eq(Database.id, id);
      return const Ok<void, Failure>(null);
    } on Exception catch (error, stack) {
      return Err<void, Failure>(_mapFailure(error, stack));
    }
  }
}

class SupabaseGpsReportRepository implements GpsReportRepository {
  SupabaseGpsReportRepository(this._supabase);

  final SupabaseConnector _supabase;

  @override
  Future<Result<GpsReport, Failure>> submitReport(GpsReport report) async {
    try {
      final row = await _supabase.client
          .from(Database.gpsReports)
          .insert(_gpsReportToMap(report))
          .select()
          .single();
      return Ok<GpsReport, Failure>(_gpsReportFromMap(row));
    } on Exception catch (error, stack) {
      return Err<GpsReport, Failure>(_mapFailure(error, stack));
    }
  }
}

class SupabaseTrackingSessionRepository implements TrackingSessionRepository {
  SupabaseTrackingSessionRepository(this._supabase);

  final SupabaseConnector _supabase;

  @override
  Future<Result<TrackingSession, Failure>> createSession(
    TrackingSession session,
  ) async {
    try {
      final row = await _supabase.client
          .from(Database.trackingSessions)
          .insert(_trackingSessionToMap(session))
          .select()
          .single();
      return Ok<TrackingSession, Failure>(_trackingSessionFromMap(row));
    } on Exception catch (error, stack) {
      return Err<TrackingSession, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<void, Failure>> stopSession(String id) async {
    try {
      await _supabase.client
          .from(Database.trackingSessions)
          .update({
            'status': 'stopped',
            'stopped_at': DateTime.now().toIso8601String(),
          })
          .eq(Database.id, id);
      return const Ok<void, Failure>(null);
    } on Exception catch (error, stack) {
      return Err<void, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Future<Result<TrackingSession, Failure>> getSession(String id) async {
    try {
      final row = await _supabase.client
          .from(Database.trackingSessions)
          .select()
          .eq(Database.id, id)
          .single();
      return Ok<TrackingSession, Failure>(_trackingSessionFromMap(row));
    } on Exception catch (error, stack) {
      return Err<TrackingSession, Failure>(_mapFailure(error, stack));
    }
  }

  @override
  Stream<Result<TrackingSession, Failure>> streamSession(String id) {
    final controller = StreamController<Result<TrackingSession, Failure>>();

    Future<void> refresh() async {
      final result = await getSession(id);
      if (!controller.isClosed) controller.add(result);
    }

    final channel = _supabase.client.channel('tracking_session_$id');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: Database.trackingSessions,
      callback: (_) => unawaited(refresh()),
    );
    channel.subscribe((status, error) {
      if (status != RealtimeSubscribeStatus.subscribed) {
        if (!controller.isClosed) {
          controller.add(
            Err<TrackingSession, Failure>(
              ServerFailure(cause: error, stackTrace: StackTrace.current),
            ),
          );
        }
      } else {
        unawaited(refresh());
      }
    });

    controller.onCancel = () {
      _supabase.client.removeChannel(channel);
    };

    return controller.stream;
  }
}

// ┌─────────────────────────────────────────────────────────────────────┐
// │ Row → domain model mapping                                          │
// └─────────────────────────────────────────────────────────────────────┘

Train _trainFromMap(Map<String, dynamic> row) => Train(
  id: row['id'] as String,
  trainNo: row['train_no'] as String,
  nameEn: row['name_en'] as String,
  nameBn: row['name_bn'] as String,
  category: row['category'] as String,
  fromStationId: row['from_station_id'] as String,
  toStationId: row['to_station_id'] as String,
  departureTime: row['departure_time'] as String,
  arrivalTime: row['arrival_time'] as String,
  duration: row['duration'] as String,
  operatingDays:
      (row['operating_days'] as List<dynamic>?)?.cast<String>() ?? const [],
  status: row['status'] as String? ?? 'ontime',
  delayMinutes: (row['delay_minutes'] as num?)?.toInt() ?? 0,
  createdAt: _toDateTime(row['created_at']),
  updatedAt: _toDateTime(row['updated_at']),
);

TrainStop _trainStopFromMap(Map<String, dynamic> row) => TrainStop(
  id: row['id'] as String,
  trainId: row['train_id'] as String,
  stationId: row['station_id'] as String,
  sequenceOrder: (row['sequence_order'] as num).toInt(),
  arrivalTime: row['arrival_time'] as String?,
  departureTime: row['departure_time'] as String?,
  platform: row['platform'] as String?,
  createdAt: _toDateTime(row['created_at']),
  updatedAt: _toDateTime(row['updated_at']),
);

Station _stationFromMap(Map<String, dynamic> row) => Station(
  id: row['id'] as String,
  nameEn: row['name_en'] as String,
  nameBn: row['name_bn'] as String,
  code: row['code'] as String,
  district: row['district'] as String,
  lat: (row['lat'] as num).toDouble(),
  lng: (row['lng'] as num).toDouble(),
  createdAt: _toDateTime(row['created_at']),
  updatedAt: _toDateTime(row['updated_at']),
);

LivePosition _livePositionFromMap(Map<String, dynamic> row) => LivePosition(
  id: row['id'] as String,
  trainId: row['train_id'] as String,
  lat: (row['lat'] as num).toDouble(),
  lng: (row['lng'] as num).toDouble(),
  speedKmh: (row['speed_kmh'] as num?)?.toDouble(),
  heading: (row['heading'] as num?)?.toDouble(),
  confidence: row['confidence'] as String? ?? 'estimated',
  source: row['source'] as String? ?? 'demo',
  updatedAt: _toDateTime(row['updated_at']),
  recordedAt: _toDateTime(row['recorded_at']),
);

SavedJourney _savedJourneyFromMap(Map<String, dynamic> row) => SavedJourney(
  id: row['id'] as String,
  userId: row['user_id'] as String,
  trainId: row['train_id'] as String?,
  routeKey: row['route_key'] as String?,
  alertEnabled: row['alert_enabled'] as bool? ?? true,
  createdAt: _toDateTime(row['created_at']),
);

GpsReport _gpsReportFromMap(Map<String, dynamic> row) => GpsReport(
  id: row['id'] as String,
  sessionId: row['session_id'] as String,
  trainId: row['train_id'] as String?,
  lat: (row['lat'] as num).toDouble(),
  lng: (row['lng'] as num).toDouble(),
  accuracyMeters: (row['accuracy_meters'] as num?)?.toDouble(),
  speedKmh: (row['speed_kmh'] as num?)?.toDouble(),
  headingDeg: (row['heading_deg'] as num?)?.toDouble(),
  deviceTs: _toDateTime(row['device_ts'])!,
  receivedAt: _toDateTime(row['received_at']),
  source: row['source'] as String? ?? 'passenger',
  validationStatus: row['validation_status'] as String? ?? 'pending',
  rejectionReason: row['rejection_reason'] as String?,
  routeMatchOk: row['route_match_ok'] as bool? ?? false,
  routeMetersOff: (row['route_meters_off'] as num?)?.toDouble(),
  progressEstimate: (row['progress_estimate'] as num?)?.toDouble(),
  createdAt: _toDateTime(row['created_at']),
);

Map<String, dynamic> _savedJourneyToMap(SavedJourney journey) =>
    <String, dynamic>{
      'user_id': journey.userId,
      if (journey.trainId != null) 'train_id': journey.trainId,
      if (journey.routeKey != null) 'route_key': journey.routeKey,
      'alert_enabled': journey.alertEnabled,
    };

Map<String, dynamic> _gpsReportToMap(GpsReport report) => <String, dynamic>{
  'session_id': report.sessionId,
  if (report.trainId != null) 'train_id': report.trainId,
  'lat': report.lat,
  'lng': report.lng,
  if (report.accuracyMeters != null) 'accuracy_meters': report.accuracyMeters,
  if (report.speedKmh != null) 'speed_kmh': report.speedKmh,
  if (report.headingDeg != null) 'heading_deg': report.headingDeg,
  'device_ts': report.deviceTs.toIso8601String(),
  'source': report.source,
  'validation_status': report.validationStatus,
  if (report.rejectionReason != null)
    'rejection_reason': report.rejectionReason,
  'route_match_ok': report.routeMatchOk,
  if (report.routeMetersOff != null) 'route_meters_off': report.routeMetersOff,
  if (report.progressEstimate != null)
    'progress_estimate': report.progressEstimate,
};

Map<String, dynamic> _trackingSessionToMap(TrackingSession session) =>
    <String, dynamic>{
      if (session.userId != null) 'user_id': session.userId,
      if (session.trainId != null) 'train_id': session.trainId,
      if (session.routeKey != null) 'route_key': session.routeKey,
      'status': session.status,
      'started_at': session.startedAt.toIso8601String(),
      if (session.stoppedAt != null)
        'stopped_at': session.stoppedAt!.toIso8601String(),
      if (session.expiresAt != null)
        'expires_at': session.expiresAt!.toIso8601String(),
      'consent_version': session.consentVersion,
    };

TrackingSession _trackingSessionFromMap(Map<String, dynamic> row) =>
    TrackingSession(
      id: row['id'] as String,
      userId: row['user_id'] as String?,
      trainId: row['train_id'] as String?,
      routeKey: row['route_key'] as String?,
      status: row['status'] as String? ?? 'active',
      startedAt: _toDateTime(row['started_at']) ?? DateTime.now(),
      stoppedAt: _toDateTime(row['stopped_at']),
      expiresAt: _toDateTime(row['expires_at']),
      consentVersion: row['consent_version'] as String? ?? '1.0',
      createdAt: _toDateTime(row['created_at']),
      updatedAt: _toDateTime(row['updated_at']),
    );

/// Parses a Supabase timestamp that may arrive as a `DateTime` or an ISO
/// `String`, returning `null` when absent.
DateTime? _toDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.parse(value.toString());
}

/// Maps Supabase/PostgREST/auth errors to the sealed [Failure] spine.
Failure _mapFailure(Object error, StackTrace stack) {
  if (error is PostgrestException) {
    switch (error.code) {
      case 'PGRST116':
      case '404':
        return NotFoundFailure(
          code: 'not_found',
          message: error.message,
          cause: error,
          stackTrace: stack,
        );
      case '23505': // unique_violation
      case '409':
        return ValidationFailure(
          code: 'validation_error',
          message: error.message,
          cause: error,
          stackTrace: stack,
        );
      default:
        return ServerFailure(
          code: 'server_error',
          message: error.message,
          cause: error,
          stackTrace: stack,
        );
    }
  }
  if (error is AuthException) {
    return AuthFailure(
      code: 'auth_error',
      message: error.message,
      cause: error,
      stackTrace: stack,
    );
  }
  if (error is SocketException || error is HttpException) {
    return NetworkFailure(
      code: 'network_error',
      cause: error,
      stackTrace: stack,
    );
  }
  return ServerFailure(
    code: 'server_error',
    message: error.toString(),
    cause: error,
    stackTrace: stack,
  );
}

// ┌─────────────────────────────────────────────────────────────────────┐
// │ Riverpod DI providers                                               │
// └─────────────────────────────────────────────────────────────────────┘

/// Provides the initialized [SupabaseConnector] singleton.
///
/// [SupabaseConnector.initialize] must be called in `main()` before any
/// repository is read.
final supabaseClientProvider = Provider<SupabaseConnector>((ref) {
  return SupabaseConnector();
});

final trainRepositoryProvider = Provider<TrainRepository>((ref) {
  return SupabaseTrainRepository(ref.watch(supabaseClientProvider));
});

final stationRepositoryProvider = Provider<StationRepository>((ref) {
  return SupabaseStationRepository(ref.watch(supabaseClientProvider));
});

final livePositionRepositoryProvider = Provider<LivePositionRepository>((ref) {
  return SupabaseLivePositionRepository(ref.watch(supabaseClientProvider));
});

final savedJourneyRepositoryProvider = Provider<SavedJourneyRepository>((ref) {
  return SupabaseSavedJourneyRepository(ref.watch(supabaseClientProvider));
});

final gpsReportRepositoryProvider = Provider<GpsReportRepository>((ref) {
  return SupabaseGpsReportRepository(ref.watch(supabaseClientProvider));
});

final trackingSessionRepositoryProvider = Provider<TrackingSessionRepository>((
  ref,
) {
  return SupabaseTrackingSessionRepository(ref.watch(supabaseClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(ref.watch(supabaseClientProvider));
});

/// Subscribes to Supabase auth state changes and pushes them into
/// [AuthNotifier] so the router guard and UI stay in sync.
final authStateSubscriptionProvider = Provider((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final notifier = ref.read(authNotifierProvider.notifier);
  final sub = repo.authStateChanges.listen((user) {
    if (user == null) {
      notifier.setSignedOut();
    } else {
      notifier.setSignedIn(onboarded: true);
    }
  });
  ref.onDispose(sub.cancel);
});
