// Opt-in live location sharing session UI for RailBondhu's crowdsourced GPS
// reporting system (§7).
//
// Explains consent (what/when/why/how long), lets the user start sharing for a
// journey, shows a persistent understandable sharing state while active, and
// allows immediate stop.
//
// Explicit opt-in, never a condition for unrelated functionality.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../data/failures.dart';
import '../data/models.dart';
import '../data/repositories.dart';
import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import 'location_permission.dart';

/// The lifecycle state of a tracking session.
enum TrackingSessionStatus { idle, active, stopped }

/// A minimal, shareable tracking session — no device identifiers.
final class TrackingSessionModel {
  const TrackingSessionModel({
    required this.sessionId,
    required this.status,
    required this.startedAt,
    this.stoppedAt,
    this.trainId,
  });

  final String sessionId;
  final TrackingSessionStatus status;
  final DateTime startedAt;
  final DateTime? stoppedAt;
  final String? trainId;

  bool get isActive => status == TrackingSessionStatus.active;

  TrackingSessionModel copyWith({
    String? sessionId,
    TrackingSessionStatus? status,
    DateTime? startedAt,
    DateTime? stoppedAt,
    String? trainId,
  }) {
    return TrackingSessionModel(
      sessionId: sessionId ?? this.sessionId,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      stoppedAt: stoppedAt ?? this.stoppedAt,
      trainId: trainId ?? this.trainId,
    );
  }
}

/// Notifier owning the tracking session state.
///
/// Persistent state indicator: once active, every screen that watches the
/// provider sees the same state, and a visible stop control is always
/// available. Sessions are persisted to Supabase via
/// [TrackingSessionRepository].
class TrackingSessionNotifier extends Notifier<TrackingSessionModel> {
  TrackingSessionRepository get _sessionRepo =>
      ref.read(trackingSessionRepositoryProvider);

  @override
  TrackingSessionModel build() {
    return TrackingSessionModel(
      sessionId: '',
      status: TrackingSessionStatus.idle,
      startedAt: DateTime(2000),
    );
  }

  /// Start sharing for a journey. Requires location permission granted.
  ///
  /// Creates a tracking session in Supabase and returns true when started.
  Future<bool> startSharing({required String trainId}) async {
    final permission = ref.read(locationPermissionNotifierProvider);
    if (permission is! LocationPermissionGranted) {
      return false;
    }

    final user = ref.read(authRepositoryProvider).currentUser;
    final session = TrackingSession(
      id: '',
      userId: user?.id,
      trainId: trainId,
      status: 'active',
      startedAt: DateTime.now(),
      consentVersion: '1.0',
    );

    final result = await _sessionRepo.createSession(session);
    if (result is Ok<TrackingSession, Failure>) {
      final created = result.value;
      state = TrackingSessionModel(
        sessionId: created.id,
        status: TrackingSessionStatus.active,
        startedAt: created.startedAt,
        trainId: created.trainId,
      );
      return true;
    }
    return false;
  }

  /// Stop sharing immediately. Persists the stopped state to Supabase.
  Future<void> stopSharing() async {
    if (state.sessionId.isNotEmpty) {
      await _sessionRepo.stopSession(state.sessionId);
    }
    state = state.copyWith(
      status: TrackingSessionStatus.stopped,
      stoppedAt: DateTime.now(),
    );
  }

  /// Reset to idle (e.g. after stopping).
  void reset() {
    state = TrackingSessionModel(
      sessionId: '',
      status: TrackingSessionStatus.idle,
      startedAt: DateTime(2000),
    );
  }
}

/// Provider for [TrackingSessionNotifier].
final trackingSessionNotifierProvider =
    NotifierProvider<TrackingSessionNotifier, TrackingSessionModel>(
      TrackingSessionNotifier.new,
    );

/// The opt-in consent + sharing control screen.
///
/// Renders the consent explanation (what/when/why/how long), a start button,
/// and — once active — a persistent sharing state indicator with an immediate
/// stop control. Background location is never used.
class TrackingSessionScreen extends ConsumerWidget {
  const TrackingSessionScreen({super.key, required this.trainId});

  final String trainId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = RBColors.of(context);
    final session = ref.watch(trackingSessionNotifierProvider);

    return Material(
      type: MaterialType.transparency,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: RBAppBar(
          leading: const SizedBox.shrink(),
          title: l10n.trackingTitleBn,
          titleBn: l10n.trackingTitleBn,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RBSpace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Consent card.
                Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(RBSpace.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.trackingTitleBn,
                          style: RBTypography.heading3(context)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: RBSpace.s),
                        Text(
                          l10n.trackingSubtitleBn,
                          style: RBTypography.body(context),
                        ),
                        const SizedBox(height: RBSpace.l),
                        _ConsentRow(
                          title: l10n.consentWhatBn,
                          label: l10n.consentWhatBn,
                        ),
                        const SizedBox(height: RBSpace.m),
                        _ConsentRow(
                          title: l10n.consentWhenBn,
                          label: l10n.consentWhenBn,
                        ),
                        const SizedBox(height: RBSpace.m),
                        _ConsentRow(
                          title: l10n.consentWhyBn,
                          label: l10n.consentWhyBn,
                        ),
                        const SizedBox(height: RBSpace.m),
                        _ConsentRow(
                          title: l10n.consentHowLongBn,
                          label: l10n.consentHowLongBn,
                        ),
                        const SizedBox(height: RBSpace.m),
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: colors.info,
                            ),
                            const SizedBox(width: RBSpace.s),
                            Expanded(
                              child: Text(
                                l10n.noBackgroundLocationBn,
                                style: RBTypography.bodySmall(context)
                                    .copyWith(color: colors.onSurfaceMuted),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: RBSpace.s),
                        Row(
                          children: [
                            Icon(Icons.shield, size: 16, color: colors.success),
                            const SizedBox(width: RBSpace.s),
                            Expanded(
                              child: Text(
                                l10n.preciseLocationNotSharedBn,
                                style: RBTypography.bodySmall(context)
                                    .copyWith(color: colors.onSurfaceMuted),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: RBSpace.l),
                // Permission state.
                _PermissionStateCard(ref: ref),
                const SizedBox(height: RBSpace.l),
                // Action / state.
                if (session.isActive) ...[
                  _ActiveSharingCard(
                    session: session,
                    trainId: trainId,
                    onStop: () => ref
                        .read(trackingSessionNotifierProvider.notifier)
                        .stopSharing(),
                  ),
                ] else ...[
                  SizedBox(
                    width: double.infinity,
                    height: kRBTouchTarget,
                    child: FilledButton.icon(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final started = await ref
                            .read(trackingSessionNotifierProvider.notifier)
                            .startSharing(trainId: trainId);
                        if (!started) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.locationDeniedBn)),
                          );
                        }
                      },
                      icon: const Icon(Icons.location_on),
                      label: Text(l10n.startSharingBn),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A single consent row: heading label + detail text.
class _ConsentRow extends StatelessWidget {
  const _ConsentRow({required this.title, required this.label});

  final String title;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: RBTypography.bodySmall(context).copyWith(
            fontWeight: FontWeight.w600,
            color: RBColors.of(context).onSurfaceMuted,
          ),
        ),
        const SizedBox(height: RBSpace.xs),
        Text(label, style: RBTypography.body(context)),
      ],
    );
  }
}

/// Permission state card — shows granted/denied/permanently denied and a
/// visible stop/grant control.
class _PermissionStateCard extends ConsumerWidget {
  const _PermissionStateCard({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = RBColors.of(context);
    final permission = ref.watch(locationPermissionNotifierProvider);

    Widget trailing;
    String subtitle;

    switch (permission) {
      case LocationPermissionGranted():
        subtitle = l10n.locationGrantedBn;
        trailing = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Granted',
              style: RBTypography.caption(context)
                  .copyWith(color: colors.success),
            ),
            const SizedBox(height: 2),
            const Icon(Icons.check_circle, size: 16, color: Colors.green),
          ],
        );
      case LocationPermissionDenied():
        subtitle = l10n.locationDeniedBn;
        trailing = SizedBox(
          width: double.infinity,
          height: kRBTouchTarget,
          child: FilledButton.tonal(
            onPressed: () =>
                ref.read(locationPermissionNotifierProvider.notifier).request(),
            child: Text(l10n.startSharingBn),
          ),
        );
      case LocationPermissionPermanentlyDenied():
        subtitle = l10n.locationPermanentlyDeniedBn;
        trailing = SizedBox(
          width: double.infinity,
          height: kRBTouchTarget,
          child: OutlinedButton.icon(
            onPressed: () => ref
                .read(locationPermissionNotifierProvider.notifier)
                .openSettings(),
            icon: const Icon(Icons.settings),
            label: const Text('Open settings'),
          ),
        );
    }

    return Card(
      elevation: 0,
      child: ListTile(
        title: Text(
          l10n.locationPermissionBn,
          style: RBTypography.body(context),
        ),
        subtitle: Text(subtitle, style: RBTypography.bodySmall(context)),
        trailing: trailing,
      ),
    );
  }
}

/// Active sharing card — persistent state indicator with immediate stop control.
class _ActiveSharingCard extends ConsumerWidget {
  const _ActiveSharingCard({
    required this.session,
    required this.trainId,
    required this.onStop,
  });

  final TrackingSessionModel session;
  final String trainId;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = RBColors.of(context);

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(RBSpace.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: RBSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.sharingActiveBn,
                        style: RBTypography.body(context)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Session ${session.sessionId} · Train $trainId',
                        style: RBTypography.caption(
                          context,
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: RBSpace.l),
            SizedBox(
              width: double.infinity,
              height: kRBTouchTarget,
              child: FilledButton.icon(
                onPressed: onStop,
                icon: const Icon(Icons.stop),
                label: Text(l10n.stopSharingBn),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.error,
                  foregroundColor: colors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
