import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../data/failures.dart';
import '../data/models.dart';
import '../data/repositories.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_router.dart';
import '../navigation/nav_provider.dart';
import '../tracking/tracking_session.dart';

/// Screen 5 — Train Details.
///
/// Train identity (name BN/EN, number, category, status),
/// origin→destination, station timeline (passed/current/upcoming),
/// track live / save actions, and schedule/route/about tabs.
class TrainDetailsScreen extends ConsumerStatefulWidget {
  const TrainDetailsScreen({super.key, required this.trainId});

  final String trainId;

  @override
  ConsumerState<TrainDetailsScreen> createState() => _TrainDetailsScreenState();
}

class _TrainDetailsScreenState extends ConsumerState<TrainDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _selectedTrainId = '';
  Train? _train;
  List<TrainStop> _stops = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadTrainData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTrainData() async {
    final trainRepo = ref.read(trainRepositoryProvider);
    final result = await trainRepo.getTrain(widget.trainId);
    switch (result) {
      case Ok(value: final train):
        setState(() {
          _train = train;
          _selectedTrainId = train.id;
        });
        _loadStops(train.id);
      case Err():
      // Handle error - keep screen in error state.
    }
  }

  Future<void> _loadStops(String trainId) async {
    final trainRepo = ref.read(trainRepositoryProvider);
    final result = await trainRepo.getTrainStops(trainId);
    switch (result) {
      case Ok(value: final stops):
        setState(() {
          _stops = stops;
        });
      case Err():
      // Handle error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    final train = _train;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: train != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    train.nameEn,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    train.nameBn,
                    style: RBTypography.bangla(
                      context,
                      color: colors.onSurfaceMuted,
                      size: 14,
                    ),
                  ),
                ],
              )
            : Text(l10n.loadingBn),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: train != null
                ? () {
                    // Save action.
                  }
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: train != null
                ? () {
                    // Share action.
                  }
                : null,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.scheduleBn),
            Tab(text: l10n.routeBn),
            Tab(text: l10n.aboutBn),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              _ScheduleTab(train: train, stops: _stops),
              _RouteTab(train: train),
              _AboutTab(train: train, onTapContact: null),
            ],
          ),
          if (train == null) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

class _ScheduleTab extends ConsumerWidget {
  const _ScheduleTab({this.train, this.stops = const []});

  final Train? train;
  final List<TrainStop> stops;

  @override
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (train == null) {
      return RBLoadingState(message: l10n.loadingBn);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(RBSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Train identity panel.
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(RBSpace.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              train!.nameEn,
                              style: RBTypography.heading2(context),
                            ),
                            Text(
                              train!.nameBn,
                              style: RBTypography.bangla(
                                context,
                                color: colors.onSurfaceMuted,
                              ),
                            ),
                            const SizedBox(height: RBSpace.s),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: RBSpace.m,
                                    vertical: RBSpace.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      RBRadius.full,
                                    ),
                                  ),
                                  child: Text(
                                    '#${train!.trainNo}',
                                    style: RBTypography.caption(context)
                                        .copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: RBSpace.m),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: RBSpace.m,
                                    vertical: RBSpace.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(
                                      RBRadius.full,
                                    ),
                                  ),
                                  child: Text(
                                    train!.category,
                                    style: RBTypography.caption(context)
                                        .copyWith(color: colors.onSurfaceMuted),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: RBSpace.m),
                      RBStatusChip(status: TrainStatus.onTime),
                    ],
                  ),
                  const SizedBox(height: RBSpace.l),
                  // Origin → destination.
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.fromBn,
                              style: RBTypography.caption(context)
                                  .copyWith(color: colors.onSurfaceDim),
                            ),
                            Text(
                              'Dhaka',
                              style: RBTypography.body(context)
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.play_arrow,
                        size: 24,
                        color: Colors.grey,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              l10n.toBn,
                              style: RBTypography.caption(context)
                                  .copyWith(color: colors.onSurfaceDim),
                            ),
                            Text(
                              'Chattogram',
                              style: RBTypography.body(context)
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: RBSpace.m),
                  // Duration.
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16, color: Colors.grey),
                      const SizedBox(width: RBSpace.s),
                      Text(
                        '${train!.duration} • ${train!.operatingDays.length} days',
                        style: RBTypography.bodySmall(context)
                            .copyWith(color: colors.onSurfaceMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: RBSpace.l),
          // Track live button.
          SizedBox(
            width: double.infinity,
            height: kRBTouchTarget,
            child: FilledButton.icon(
              onPressed: () {
                // Start tracking session for this train.
                ref
                    .read(trackingSessionNotifierProvider.notifier)
                    .startSharing(trainId: train!.id);
                // Navigate to tracking session.
              },
              icon: const Icon(Icons.live_tv),
              label: Text(l10n.trackLiveBn),
            ),
          ),
          const SizedBox(height: RBSpace.s),
          // Demo data note.
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: RBSpace.m,
              vertical: RBSpace.xs,
            ),
            decoration: BoxDecoration(
              color: colors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(RBRadius.sm),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: colors.error),
                const SizedBox(width: RBSpace.s),
                Text(
                  l10n.demoDataBn,
                  style: RBTypography.caption(context).copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: RBColors.of(context).error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: RBSpace.l),
          // Station timeline.
          Text(l10n.scheduleBn, style: RBTypography.heading3(context)),
          const SizedBox(height: RBSpace.m),
          RBProgressBar(
            stations: stops.isEmpty
                ? [train!.nameEn, 'Destination']
                : [train!.nameEn, ...stops.map((s) => 'Station')],
            currentIndex: stops.length > 1 ? 1 : 0,
          ),
          const SizedBox(height: RBSpace.m),
          // Detailed stops list.
          ...List.generate(stops.isEmpty ? 5 : stops.length, (i) {
            final isPassed = i < 2;
            final isCurrent = i == 2;
            return RBStationRow(
              time: ['07:00', '07:22', '10:42', '11:35', '12:30'][i],
              station: i == 0
                  ? 'Dhaka'
                  : i == 1
                  ? 'Airport'
                  : 'Station $i',
              stationBn: i == 0
                  ? 'ঢাকা'
                  : i == 1
                  ? 'বিমানবন্দর'
                  : 'স্টেশন $i',
              platform: i == 0
                  ? '1'
                  : i == 4
                  ? '2'
                  : null,
              isCurrent: isCurrent,
              isPassed: isPassed,
              status: TrainStatus.onTime,
            );
          }),
        ],
      ),
    );
  }
}

class _RouteTab extends StatelessWidget {
  const _RouteTab({this.train});

  final Train? train;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(RBSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Route summary card.
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(RBSpace.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('পথ রুট', style: RBTypography.heading3(context)),
                  const SizedBox(height: RBSpace.m),
                  // Route visualization.
                  Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(RBRadius.md),
                    ),
                    child: Center(
                      child: Icon(Icons.map, size: 48, color: colors.accent),
                    ),
                  ),
                  const SizedBox(height: RBSpace.m),
                  // Route info.
                  Text('Distance: 245 km', style: RBTypography.body(context)),
                  const SizedBox(height: RBSpace.s),
                  Text(
                    'Stops: 8 intermediate stations',
                    style: RBTypography.body(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: RBSpace.l),
          const Text('Route details will be shown here'),
        ],
      ),
    );
  }
}

class _AboutTab extends ConsumerWidget {
  const _AboutTab({this.train, required this.onTapContact});

  final Train? train;
  final VoidCallback? onTapContact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(RBSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(RBSpace.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.aboutAppBn, style: RBTypography.heading3(context)),
                  const SizedBox(height: RBSpace.m),
                  _InfoRow(context, l10n.trainNoBn, train?.trainNo ?? ''),
                  _InfoRow(context, l10n.categoryBn, train?.category ?? ''),
                  _InfoRow(context, l10n.routeBn, 'Dhaka → Chattogram'),
                  _InfoRow(context, 'Duration', train?.duration ?? ''),
                  _InfoRow(context, 'Operator', 'Bangladesh Railway'),
                ],
              ),
            ),
          ),
          const SizedBox(height: RBSpace.l),
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(RBSpace.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('প্রশ্নাত্মা', style: RBTypography.heading3(context)),
                  const SizedBox(height: RBSpace.m),
                  const Text(
                    'Sonar Bangla Express (726) বাংলাদেশ সিআর এস্টের একটি ইন্টারসিটি ট্রেন। '
                    'এটি ঢাকা থেকে চট্টগ্রাম পর্যন্ত যায়।',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: RBSpace.l),
          Center(
            child: Text(
              'RailBondhu v1.0.0',
              style: RBTypography.caption(context)
                  .copyWith(color: colors.onSurfaceMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _InfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RBSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: RBTypography.bodySmall(context)
                  .copyWith(color: Colors.grey),
            ),
          ),
          Text(value, style: RBTypography.bodySmall(context)),
        ],
      ),
    );
  }
}
