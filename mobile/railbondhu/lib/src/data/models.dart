// Immutable value classes for RailBondhu's domain model.
//
// Every class is immutable (final fields), supports [copyWith], and implements
// true value equality ([==] and [hashCode]) over all fields. Timestamps are
// [DateTime]; UUIDs are plain [String]s.

/// A railway station.
class Station {
  const Station({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.code,
    required this.district,
    required this.lat,
    required this.lng,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String nameEn;
  final String nameBn;
  final String code;
  final String district;
  final double lat;
  final double lng;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Station copyWith({
    String? id,
    String? nameEn,
    String? nameBn,
    String? code,
    String? district,
    double? lat,
    double? lng,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Station(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameBn: nameBn ?? this.nameBn,
      code: code ?? this.code,
      district: district ?? this.district,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Station &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nameEn == other.nameEn &&
          nameBn == other.nameBn &&
          code == other.code &&
          district == other.district &&
          lat == other.lat &&
          lng == other.lng &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    nameEn,
    nameBn,
    code,
    district,
    lat,
    lng,
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'Station(id: $id, code: $code, name: $nameEn)';
}

/// A train service between two stations.
class Train {
  const Train({
    required this.id,
    required this.trainNo,
    required this.nameEn,
    required this.nameBn,
    required this.category,
    required this.fromStationId,
    required this.toStationId,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    this.operatingDays = const [],
    this.status = 'ontime',
    this.delayMinutes = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String trainNo;
  final String nameEn;
  final String nameBn;
  final String category; // Intercity | Express | Mail | Local
  final String fromStationId;
  final String toStationId;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final List<String> operatingDays;
  final String status; // ontime | delayed | early | unknown
  final int delayMinutes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Train copyWith({
    String? id,
    String? trainNo,
    String? nameEn,
    String? nameBn,
    String? category,
    String? fromStationId,
    String? toStationId,
    String? departureTime,
    String? arrivalTime,
    String? duration,
    List<String>? operatingDays,
    String? status,
    int? delayMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Train(
      id: id ?? this.id,
      trainNo: trainNo ?? this.trainNo,
      nameEn: nameEn ?? this.nameEn,
      nameBn: nameBn ?? this.nameBn,
      category: category ?? this.category,
      fromStationId: fromStationId ?? this.fromStationId,
      toStationId: toStationId ?? this.toStationId,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      duration: duration ?? this.duration,
      operatingDays: operatingDays ?? this.operatingDays,
      status: status ?? this.status,
      delayMinutes: delayMinutes ?? this.delayMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Train &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          trainNo == other.trainNo &&
          nameEn == other.nameEn &&
          nameBn == other.nameBn &&
          category == other.category &&
          fromStationId == other.fromStationId &&
          toStationId == other.toStationId &&
          departureTime == other.departureTime &&
          arrivalTime == other.arrivalTime &&
          duration == other.duration &&
          listEquals(operatingDays, other.operatingDays) &&
          status == other.status &&
          delayMinutes == other.delayMinutes &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    trainNo,
    nameEn,
    nameBn,
    category,
    fromStationId,
    toStationId,
    departureTime,
    arrivalTime,
    duration,
    operatingDays,
    status,
    delayMinutes,
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'Train(id: $id, no: $trainNo, name: $nameEn)';
}

/// A scheduled stop of a train at a station.
class TrainStop {
  const TrainStop({
    required this.id,
    required this.trainId,
    required this.stationId,
    required this.sequenceOrder,
    this.arrivalTime,
    this.departureTime,
    this.platform,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String trainId;
  final String stationId;
  final int sequenceOrder;
  final String? arrivalTime;
  final String? departureTime;
  final String? platform;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TrainStop copyWith({
    String? id,
    String? trainId,
    String? stationId,
    int? sequenceOrder,
    String? arrivalTime,
    String? departureTime,
    String? platform,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TrainStop(
      id: id ?? this.id,
      trainId: trainId ?? this.trainId,
      stationId: stationId ?? this.stationId,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      departureTime: departureTime ?? this.departureTime,
      platform: platform ?? this.platform,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrainStop &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          trainId == other.trainId &&
          stationId == other.stationId &&
          sequenceOrder == other.sequenceOrder &&
          arrivalTime == other.arrivalTime &&
          departureTime == other.departureTime &&
          platform == other.platform &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    trainId,
    stationId,
    sequenceOrder,
    arrivalTime,
    departureTime,
    platform,
    createdAt,
    updatedAt,
  );

  @override
  String toString() =>
      'TrainStop(train: $trainId, station: $stationId, seq: $sequenceOrder)';
}

/// The last known live position of a train.
class LivePosition {
  const LivePosition({
    required this.id,
    required this.trainId,
    required this.lat,
    required this.lng,
    this.speedKmh,
    this.heading,
    this.confidence = 'estimated',
    this.source = 'demo',
    this.updatedAt,
    this.recordedAt,
  });

  final String id;
  final String trainId;
  final double lat;
  final double lng;
  final double? speedKmh;
  final double? heading;
  final String confidence; // operator | passenger | estimated
  final String source; // operator | passenger | demo
  final DateTime? updatedAt;
  final DateTime? recordedAt;

  LivePosition copyWith({
    String? id,
    String? trainId,
    double? lat,
    double? lng,
    double? speedKmh,
    double? heading,
    String? confidence,
    String? source,
    DateTime? updatedAt,
    DateTime? recordedAt,
  }) {
    return LivePosition(
      id: id ?? this.id,
      trainId: trainId ?? this.trainId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      speedKmh: speedKmh ?? this.speedKmh,
      heading: heading ?? this.heading,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
      updatedAt: updatedAt ?? this.updatedAt,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LivePosition &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          trainId == other.trainId &&
          lat == other.lat &&
          lng == other.lng &&
          speedKmh == other.speedKmh &&
          heading == other.heading &&
          confidence == other.confidence &&
          source == other.source &&
          updatedAt == other.updatedAt &&
          recordedAt == other.recordedAt;

  @override
  int get hashCode => Object.hash(
    id,
    trainId,
    lat,
    lng,
    speedKmh,
    heading,
    confidence,
    source,
    updatedAt,
    recordedAt,
  );

  @override
  String toString() => 'LivePosition(train: $trainId, $lat,$lng)';
}

/// A voluntary passenger GPS report for a tracking session.
class GpsReport {
  const GpsReport({
    required this.id,
    required this.sessionId,
    this.trainId,
    required this.lat,
    required this.lng,
    this.accuracyMeters,
    this.speedKmh,
    this.headingDeg,
    required this.deviceTs,
    this.receivedAt,
    this.source = 'passenger',
    this.validationStatus = 'pending',
    this.rejectionReason,
    this.routeMatchOk = false,
    this.routeMetersOff,
    this.progressEstimate,
    this.createdAt,
  });

  final String id;
  final String sessionId;
  final String? trainId;
  final double lat;
  final double lng;
  final double? accuracyMeters;
  final double? speedKmh;
  final double? headingDeg;
  final DateTime deviceTs;
  final DateTime? receivedAt;
  final String source; // passenger | operator | demo
  final String validationStatus; // pending | accepted | rejected
  final String? rejectionReason;
  final bool routeMatchOk;
  final double? routeMetersOff;
  final double? progressEstimate; // 0..1
  final DateTime? createdAt;

  GpsReport copyWith({
    String? id,
    String? sessionId,
    String? trainId,
    double? lat,
    double? lng,
    double? accuracyMeters,
    double? speedKmh,
    double? headingDeg,
    DateTime? deviceTs,
    DateTime? receivedAt,
    String? source,
    String? validationStatus,
    String? rejectionReason,
    bool? routeMatchOk,
    double? routeMetersOff,
    double? progressEstimate,
    DateTime? createdAt,
  }) {
    return GpsReport(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      trainId: trainId ?? this.trainId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      speedKmh: speedKmh ?? this.speedKmh,
      headingDeg: headingDeg ?? this.headingDeg,
      deviceTs: deviceTs ?? this.deviceTs,
      receivedAt: receivedAt ?? this.receivedAt,
      source: source ?? this.source,
      validationStatus: validationStatus ?? this.validationStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      routeMatchOk: routeMatchOk ?? this.routeMatchOk,
      routeMetersOff: routeMetersOff ?? this.routeMetersOff,
      progressEstimate: progressEstimate ?? this.progressEstimate,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GpsReport &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          sessionId == other.sessionId &&
          trainId == other.trainId &&
          lat == other.lat &&
          lng == other.lng &&
          accuracyMeters == other.accuracyMeters &&
          speedKmh == other.speedKmh &&
          headingDeg == other.headingDeg &&
          deviceTs == other.deviceTs &&
          receivedAt == other.receivedAt &&
          source == other.source &&
          validationStatus == other.validationStatus &&
          rejectionReason == other.rejectionReason &&
          routeMatchOk == other.routeMatchOk &&
          routeMetersOff == other.routeMetersOff &&
          progressEstimate == other.progressEstimate &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    trainId,
    lat,
    lng,
    accuracyMeters,
    speedKmh,
    headingDeg,
    deviceTs,
    receivedAt,
    source,
    validationStatus,
    rejectionReason,
    routeMatchOk,
    routeMetersOff,
    progressEstimate,
    createdAt,
  );

  @override
  String toString() => 'GpsReport(session: $sessionId, $lat,$lng)';
}

/// A passenger-initiated live tracking session.
class TrackingSession {
  const TrackingSession({
    required this.id,
    this.userId,
    this.trainId,
    this.routeKey,
    this.status = 'active',
    required this.startedAt,
    this.stoppedAt,
    this.expiresAt,
    this.consentVersion = '1.0',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String? userId;
  final String? trainId;
  final String? routeKey;
  final String status; // active | stopped | expired
  final DateTime startedAt;
  final DateTime? stoppedAt;
  final DateTime? expiresAt;
  final String consentVersion;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TrackingSession copyWith({
    String? id,
    String? userId,
    String? trainId,
    String? routeKey,
    String? status,
    DateTime? startedAt,
    DateTime? stoppedAt,
    DateTime? expiresAt,
    String? consentVersion,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TrackingSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      trainId: trainId ?? this.trainId,
      routeKey: routeKey ?? this.routeKey,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      stoppedAt: stoppedAt ?? this.stoppedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      consentVersion: consentVersion ?? this.consentVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrackingSession &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          trainId == other.trainId &&
          routeKey == other.routeKey &&
          status == other.status &&
          startedAt == other.startedAt &&
          stoppedAt == other.stoppedAt &&
          expiresAt == other.expiresAt &&
          consentVersion == other.consentVersion &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    trainId,
    routeKey,
    status,
    startedAt,
    stoppedAt,
    expiresAt,
    consentVersion,
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'TrackingSession(id: $id, status: $status)';
}

/// A user's saved journey (bookmarked train).
class SavedJourney {
  const SavedJourney({
    required this.id,
    required this.userId,
    this.trainId,
    this.routeKey,
    this.alertEnabled = true,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String? trainId;
  final String? routeKey;
  final bool alertEnabled;
  final DateTime? createdAt;

  SavedJourney copyWith({
    String? id,
    String? userId,
    String? trainId,
    String? routeKey,
    bool? alertEnabled,
    DateTime? createdAt,
  }) {
    return SavedJourney(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      trainId: trainId ?? this.trainId,
      routeKey: routeKey ?? this.routeKey,
      alertEnabled: alertEnabled ?? this.alertEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedJourney &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          trainId == other.trainId &&
          routeKey == other.routeKey &&
          alertEnabled == other.alertEnabled &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      Object.hash(id, userId, trainId, routeKey, alertEnabled, createdAt);

  @override
  String toString() => 'SavedJourney(id: $id, user: $userId)';
}

bool listEquals<T>(List<T>? a, List<T>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
