import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../data/failures.dart';
import '../data/models.dart';
import '../data/repositories.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_router.dart';
import '../navigation/nav_provider.dart';

/// Screen 6 — Station Information.
///
/// Station title BN/EN, map preview, departures/arrivals/info tabs,
/// and serving trains list.
class StationScreen extends ConsumerStatefulWidget {
  const StationScreen({super.key, required this.stationId});

  final String stationId;

  @override
  ConsumerState<StationScreen> createState() => _StationScreenState();
}

class _StationScreenState extends ConsumerState<StationScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  Station? _station;
  List<Train> _servingTrains = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStationData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStationData() async {
    final stationRepo = ref.read(stationRepositoryProvider);
    final result = await stationRepo.getStation(widget.stationId);
    switch (result) {
      case Ok(value: final station):
        setState(() {
          _station = station;
        });
        _loadServingTrains(station.id);
      case Err():
        // Handle error
    }
  }

  Future<void> _loadServingTrains(String stationId) async {
    final stationRepo = ref.read(stationRepositoryProvider);
    final result = await stationRepo.getStationTrains(stationId);
    switch (result) {
      case Ok(value: final trains):
        setState(() {
          _servingTrains = trains;
        });
      case Err():
        // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    final station = _station;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: station != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    station.nameEn,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    station.nameBn,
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
            icon: const Icon(Icons.map),
            onPressed: () {
              // Navigate to map.
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share station.
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.mapBn),
            Tab(text: l10n.mapBn),
            Tab(text: l10n.routeBn),
          ],
        ),
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              _MapTab(station: station),
              _InfoTab(station: station),
              _ServingTrainsTab(trains: _servingTrains),
            ],
          ),
          if (station == null) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}

class _MapTab extends StatelessWidget {
  const _MapTab({this.station});

  final Station? station;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(RBSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Station header card.
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(RBSpace.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station?.nameEn ?? 'Station',
                    style: RBTypography.heading2(context),
                  ),
                  Text(
                    station?.nameBn ?? 'স্টেশন',
                    style: RBTypography.bangla(
                      context,
                      color: colors.onSurfaceMuted,
                    ),
                  ),
                  const SizedBox(height: RBSpace.m),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: colors.accent),
                      const SizedBox(width: RBSpace.s),
                      Text(
                        '${station?.district ?? 'District'}, Bangladesh',
                        style: RBTypography.body(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: RBSpace.s),
                  Row(
                    children: [
                      const Icon(Icons.code, size: 16, color: Colors.grey),
                      const SizedBox(width: RBSpace.s),
                      Text(
                        station?.code ?? 'CODE',
                        style: RBTypography.mono(context).copyWith(
                          color: colors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: RBSpace.l),
          // Map preview.
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(RBSpace.l),
              child: SizedBox(
                height: 200,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: station != null
                        ? LatLng(station!.lat, station!.lng)
                        : const LatLng(23.7373, 90.4056),
                    initialZoom: 14,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName: 'app.railbondhu.railbondhu',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: station != null
                              ? LatLng(station!.lat, station!.lng)
                              : LatLng(23.7373, 90.4056),
                          width: 40,
                          height: 40,
                          child: Container(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTab extends StatelessWidget {
  const _InfoTab({this.station});

  final Station? station;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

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
                  Text(
                    'স্টেশন তথ্য',
                    style: RBTypography.heading3(context),
                  ),
                  const SizedBox(height: RBSpace.m),
                  _InfoRow(context, Icons.code, 'কোড', station?.code ?? '---'),
                  _InfoRow(context, Icons.place, 'জেলা', station?.district ?? '---'),
                  _InfoRow(context, Icons.phone, 'কন্ট্যাক্ট', 'N/A'),
                  _InfoRow(context, Icons.access_time, 'সার্ভিস', '২৪ ঘণ্টা'),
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
                  Text(
                    'সুবিধা',
                    style: RBTypography.heading3(context),
                  ),
                  const SizedBox(height: RBSpace.m),
                  const SizedBox(
                    child: Text(
                      '• মেয়াদো বাসা\n'
                      '• রেস্টুরেন্ট\n'
                      '• দোকান\n'
                      '• ওয়াই-ফাই\n'
                      '• ট্যুল ক্লেক',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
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
                  Text(
                    'মন্তব্য',
                    style: RBTypography.heading3(context),
                  ),
                  const SizedBox(height: RBSpace.m),
                  const SizedBox(
                    child: Text(
                      'This is a demo info tab with placeholder content.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _InfoRow(BuildContext context, IconData icon, String label, String value) {
    final colors = RBColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RBSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: RBSpace.s),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: RBTypography.caption(context).copyWith(color: Colors.grey),
            ),
          ),
          const SizedBox(width: RBSpace.s),
          Expanded(
            child: Text(
              value,
              style: RBTypography.body(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServingTrainsTab extends StatelessWidget {
  const _ServingTrainsTab({this.trains = const []});

  final List<Train> trains;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (trains.isEmpty) {
      return const RBEmptyState(
        icon: Icons.train,
        title: 'No trains serving this station',
        subtitle: 'This is demo data.',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(RBSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...trains.map((train) => Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: RBSpace.m),
            child: ListTile(
              contentPadding: const EdgeInsets.all(RBSpace.m),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(RBRadius.sm),
                ),
                child: Icon(Icons.train, size: 24, color: colors.accent),
              ),
              title: Text(
                train.nameEn,
                style: RBTypography.body(context).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                '#${train.trainNo} • ${train.departureTime} → ${train.arrivalTime}',
                style: RBTypography.caption(context).copyWith(
                  color: colors.onSurfaceMuted,
                ),
              ),
              trailing: RBStatusChip(status: TrainStatus.onTime),
              onTap: () {
                // Navigate to train details.
              },
            ),
          )).toList(),
        ],
      ),
    );
  }
}