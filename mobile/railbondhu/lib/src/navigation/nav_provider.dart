// Navigation state for RailBondhu.
//
// A single Riverpod [Notifier] owns the app's navigation concerns that live
// outside the router itself: the current screen, the back stack, and the
// currently selected train/station. All state is immutable; every transition
// assigns a new value via [copyWith], never in place.
//
// Screens read `navProvider` to react to navigation state (e.g. highlight the
// active tab, restore the selected journey) and call intent methods to move
// through history or change selection without leaking imperative Navigator
// calls into widgets.

import 'package:flutter/foundation.dart';
import 'package:riverpod/riverpod.dart';

import 'screen_constants.dart';

/// Immutable navigation state.
///
/// [location] is the current router location (synced from `GoRouter` via a
/// route listener in `app_router.dart`).
/// [backStack] holds the locations visited in order, most recent last.
/// [selectedTrain] / [selectedStation] are the last identity the user opened
/// (deep-linkable path params live in the router; this is the in-memory
/// mirror used to restore context when returning to a screen).
@immutable
class NavState {
  const NavState({
    required this.location,
    this.backStack = const [],
    this.selectedTrain,
    this.selectedStation,
  });

  /// Current router location.
  final String location;

  /// Visited locations in order, most recent last.
  final List<String> backStack;

  /// Last train the user opened (path id), if any.
  final String? selectedTrain;

  /// Last station the user opened (path id), if any.
  final String? selectedStation;

  NavState copyWith({
    String? location,
    List<String>? backStack,
    String? selectedTrain,
    String? selectedStation,
    bool clearSelectedTrain = false,
    bool clearSelectedStation = false,
  }) {
    return NavState(
      location: location ?? this.location,
      backStack: backStack ?? this.backStack,
      selectedTrain: clearSelectedTrain
          ? null
          : (selectedTrain ?? this.selectedTrain),
      selectedStation: clearSelectedStation
          ? null
          : (selectedStation ?? this.selectedStation),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NavState &&
          runtimeType == other.runtimeType &&
          location == other.location &&
          _listEquals(backStack, other.backStack) &&
          selectedTrain == other.selectedTrain &&
          selectedStation == other.selectedStation;

  @override
  int get hashCode =>
      Object.hash(location, backStack, selectedTrain, selectedStation);

  @override
  String toString() =>
      'NavState(location: $location, backStack: $backStack, train: $selectedTrain, station: $selectedStation)';
}

/// Auth session snapshot consumed by the router's redirect guard.
///
/// Kept here because the guard is navigation-adjacent state. It is a pure
/// snapshot: the redirect function reads it and returns a location, with no
/// I/O and no side effects.
@immutable
sealed class AuthState {
  const AuthState();
}

/// Auth session still resolving (splash renders while this is current).
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

/// No session — user must sign in.
class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

/// Signed in. [onboarded] is false on first launch, true once onboarding done.
class AuthSignedIn extends AuthState {
  const AuthSignedIn({required this.onboarded});
  final bool onboarded;
}

/// Holds the live auth state so the router's [refreshListenable] can re-run
/// the redirect guard when it changes.
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthUnknown();

  void setUnknown() => state = const AuthUnknown();
  void setSignedOut() => state = const AuthSignedOut();
  void setSignedIn({required bool onboarded}) {
    state = AuthSignedIn(onboarded: onboarded);
  }
}

/// Exposes the current auth state.
final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

/// Intent-driven navigation state controller.
///
/// Use [NavNotifier.go] to replace the stack (tab roots, post-login home),
/// [NavNotifier.push] to stack a screen you pop back from (a detail), and
/// [NavNotifier.pop] to return one level. Selection changes are deliberate
/// actions — opening a train or station — so the shell can restore journey
/// context when the user returns.
class NavNotifier extends Notifier<NavState> {
  @override
  NavState build() {
    return const NavState(location: AppRoutes.splash);
  }

  /// Record a new location (called by the router's route listener).
  void setLocation(String location) {
    if (state.location == location) return;
    // Build a fresh list so we never mutate the previous state's back stack.
    state = state.copyWith(
      location: location,
      backStack: [...state.backStack, location],
    );
  }

  /// Replace the whole stack: tab roots, post-login home, "start over".
  void go(String location) {
    setLocation(location);
  }

  /// Push a screen you expect to pop back from (a detail, a modal flow).
  void push(String location) {
    setLocation(location);
  }

  /// Return one level, optionally restoring the previous location.
  void pop() {
    final stack = List<String>.from(state.backStack);
    if (stack.isNotEmpty) stack.removeLast();
    final previous = stack.isEmpty ? AppRoutes.home : stack.last;
    state = state.copyWith(location: previous, backStack: stack);
  }

  /// Remember the train the user opened so journey context survives return.
  void selectTrain(String trainId) {
    state = state.copyWith(selectedTrain: trainId);
  }

  /// Remember the station the user opened so journey context survives return.
  void selectStation(String stationId) {
    state = state.copyWith(selectedStation: stationId);
  }

  /// Clear the remembered train/station (e.g. on logout).
  void clearSelection() {
    state = state.copyWith(
      clearSelectedTrain: true,
      clearSelectedStation: true,
    );
  }
}

/// Exposes the current navigation state.
final navProvider = NotifierProvider<NavNotifier, NavState>(NavNotifier.new);

bool _listEquals<T>(List<T>? a, List<T>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
