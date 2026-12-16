// Opt-in location permission handling for RailBondhu's crowdsourced GPS
// reporting system (§7).
//
// Follows the explain-then-request pattern: the UI explains *why* location is
// needed before any permission request is made, only requests while the app is
// in the foreground, and never treats location as a condition for unrelated
// functionality.
//
// All side effects (permission_handler, geolocator) live behind an injected
// interface so the feature can be tested without real platform channels.

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// The result of a location permission request.
sealed class LocationPermissionResult {
  const LocationPermissionResult();
}

/// Permission granted — location may be used in the foreground.
final class LocationPermissionGranted extends LocationPermissionResult {
  const LocationPermissionGranted();
}

/// Permission denied — user said no; may ask again later.
final class LocationPermissionDenied extends LocationPermissionResult {
  const LocationPermissionDenied();
}

/// Permission permanently denied — user checked "don't ask again"; must open
/// app settings to change.
final class LocationPermissionPermanentlyDenied
    extends LocationPermissionResult {
  const LocationPermissionPermanentlyDenied();
}

/// An injected interface for platform location permissions so the feature is
/// testable without real permission channels.
abstract class LocationPermissionService {
  /// Current permission status without requesting.
  Future<PermissionStatus> status();

  /// Explain-then-request: request foreground location permission once.
  ///
  /// Returns [LocationPermissionGranted], [LocationPermissionDenied], or
  /// [LocationPermissionPermanentlyDenied].
  Future<LocationPermissionResult> requestForeground();

  /// Open the app's settings page so the user can change permissions manually.
  Future<void> openAppSettings();
}

/// Real implementation backed by `permission_handler`.
class PermissionHandlerLocationService implements LocationPermissionService {
  @override
  Future<PermissionStatus> status() async => await Permission.location.status;

  @override
  Future<LocationPermissionResult> requestForeground() async {
    final status = await Permission.location.request();
    return switch (status) {
      PermissionStatus.granted ||
      PermissionStatus.limited => const LocationPermissionGranted(),
      PermissionStatus.permanentlyDenied =>
        const LocationPermissionPermanentlyDenied(),
      _ => const LocationPermissionDenied(),
    };
  }

  @override
  Future<void> openAppSettings() async {
    await openAppSettings();
  }
}

/// Riverpod provider for the location permission service (overridable in tests).
final locationPermissionServiceProvider = Provider<LocationPermissionService>((
  ref,
) {
  return PermissionHandlerLocationService();
});

/// Notifier owning the location permission state for the sharing feature.
///
/// Foreground-only by default: never requests background location, and exposes
/// a visible stop control so sharing can be ended immediately.
class LocationPermissionNotifier extends Notifier<LocationPermissionResult> {
  @override
  LocationPermissionResult build() => const LocationPermissionDenied();

  /// Check current status without requesting.
  Future<void> checkStatus() async {
    final service = ref.read(locationPermissionServiceProvider);
    final status = await service.status();
    state = switch (status) {
      PermissionStatus.granted ||
      PermissionStatus.limited => const LocationPermissionGranted(),
      PermissionStatus.permanentlyDenied =>
        const LocationPermissionPermanentlyDenied(),
      _ => const LocationPermissionDenied(),
    };
  }

  /// Explain-then-request: ask for foreground location permission once.
  Future<LocationPermissionResult> request() async {
    final service = ref.read(locationPermissionServiceProvider);
    final result = await service.requestForeground();
    state = result;
    return result;
  }

  /// Open app settings so the user can re-enable permissions manually.
  Future<void> openSettings() async {
    final service = ref.read(locationPermissionServiceProvider);
    await service.openAppSettings();
    await checkStatus();
  }
}

/// Exposes [LocationPermissionNotifier].
final locationPermissionNotifierProvider =
    NotifierProvider<LocationPermissionNotifier, LocationPermissionResult>(
      LocationPermissionNotifier.new,
    );
