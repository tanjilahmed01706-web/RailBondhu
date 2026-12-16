import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../data/repositories.dart';
import '../navigation/app_router.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';

/// Screen 4 — Search & filter.
///
/// Train and station discovery with segmented tabs, debounced-ready query
/// input, recent searches, and filter chips. Results use shared train/station
/// rows from the design system components.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';
  bool _showTrains = true;

  List<Train> _demoTrains = [];
  List<Station> _demoStations = [];

  @override
  void initState() {
    super.initState();
    _loadDemoData();
  }

  void _loadDemoData() {
    setState(() {
      _demoTrains = [
        Train(
          id: 't001',
          trainNo: '726',
          nameEn: 'Sonar Bangla Express',
          nameBn: 'সোনার বাংলা এক্সপ্রেস',
          category: 'Intercity',
          fromStationId: 'dhaka',
          toStationId: 'chittagong',
          departureTime: '07:00',
          arrivalTime: '12:30',
          duration: '5h 30m',
          operatingDays: ['Mon', 'Wed', 'Fri'],
        ),
        Train(
          id: 't002',
          trainNo: '709',
          nameEn: 'Meghna Express',
          nameBn: 'মেঘনা এক্সপ্রেস',
          category: 'Express',
          fromStationId: 'dhaka',
          toStationId: 'comilla',
          departureTime: '08:30',
          arrivalTime: '15:45',
          duration: '7h 15m',
          operatingDays: ['Tue', 'Thu', 'Sat'],
        ),
        Train(
          id: 't003',
          trainNo: '753',
          nameEn: 'Padma Express',
          nameBn: 'পদ্মা এক্সপ্রেস',
          category: 'Express',
          fromStationId: 'dhaka',
          toStationId: 'rajshahi',
          departureTime: '06:15',
          arrivalTime: '10:45',
          duration: '4h 30m',
          operatingDays: ['Daily'],
        ),
        Train(
          id: 't004',
          trainNo: '771',
          nameEn: 'Mohanagar Express',
          nameBn: 'মহানগর এক্সপ্রেস',
          category: 'Mail',
          fromStationId: 'dhaka',
          toStationId: 'hyd',
          departureTime: '21:00',
          arrivalTime: '03:30',
          duration: '6h 30m',
          operatingDays: ['Sun', 'Tue'],
        ),
      ];

      _demoStations = [
        Station(
          id: 's01',
          nameEn: 'Dhaka',
          nameBn: 'ঢাকা',
          code: 'DHKA',
          district: 'Dhaka',
          lat: 23.7373,
          lng: 90.4056,
        ),
        Station(
          id: 's02',
          nameEn: 'Chattogram',
          nameBn: 'চট্টগ্রাম',
          code: 'CGP',
          district: 'Chattogram',
          lat: 22.3328,
          lng: 91.8228,
        ),
        Station(
          id: 's03',
          nameEn: 'Rajshahi',
          nameBn: 'রাজশাহী',
          code: 'RJP',
          district: 'Rajshahi',
          lat: 24.3745,
          lng: 88.6833,
        ),
        Station(
          id: 's04',
          nameEn: 'Sylhet',
          nameBn: 'সিলেট',
          code: 'SYL',
          district: 'Sylhet',
          lat: 24.8946,
          lng: 91.8692,
        ),
        Station(
          id: 's05',
          nameEn: 'Comilla',
          nameBn: 'কুমিল্লা',
          code: 'CUM',
          district: 'Comilla',
          lat: 23.6918,
          lng: 91.4347,
        ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand header with back.
            RBAppBar(
              leading: const SizedBox.shrink(),
              title: l10n.searchTitleBn,
              titleBn: l10n.searchTitleBn,
              actions: [
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () {
                    // Open filters modal.
                  },
                ),
              ],
            ),
            // Content.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(RBSpace.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search field.
                    TextField(
                      decoration: InputDecoration(
                        hintText: l10n.searchPlaceholderBn,
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Segmented tabs for Trains / Stations.
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.train),
                          label: Text('Trains'),
                        ),
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.location_on),
                          label: Text('Stations'),
                        ),
                      ],
                      selected: {_showTrains},
                      onSelectionChanged: (s) => setState(() => _showTrains = s.first),
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Filter chips for category.
                    Wrap(
                      spacing: RBSpace.s,
                      runSpacing: RBSpace.s,
                      children: [
                        _Chip(
                          label: l10n.allBn,
                          selected: true,
                          onTap: () {},
                        ),
                        _Chip(
                          label: 'Intercity',
                          selected: false,
                          onTap: () {},
                        ),
                        _Chip(
                          label: 'Express',
                          selected: false,
                          onTap: () {},
                        ),
                        _Chip(
                          label: 'Mail',
                          selected: false,
                          onTap: () {},
                        ),
                        _Chip(
                          label: 'Local',
                          selected: false,
                          onTap: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Results section.
                    Text(
                      _showTrains
                          ? '${l10n.trainsBn} (${_demoTrains.length})'
                          : '${l10n.stationsBn} (${_demoStations.length})',
                      style: RBTypography.heading3(context),
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Results list.
                    ...(_showTrains ? _demoTrains : _demoStations).asMap().entries.map((e) {
                      final item = e.value;

                      if (_showTrains) {
                        final train = item as Train;
                        return _TrainSearchResult(
                          train: train,
                          onTap: () {
                            ref.read(navProvider.notifier).selectTrain(train.id);
                            ref.read(navProvider.notifier).go(AppRoutes.train(train.id));
                          },
                        );
                      } else {
                        final station = item as Station;
                        return _StationSearchResult(
                          station: station,
                          onTap: () {
                            ref.read(navProvider.notifier).selectStation(station.id);
                            ref.read(navProvider.notifier).go(AppRoutes.station(station.id));
                          },
                        );
                      }
                    }).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: RBBottomNav(
        currentIndex: 1,
        onTap: (index) {},
        items: const [
          RBBottomNavItem(icon: Icons.home_filled, activeIcon: Icons.home_filled, label: 'Home'),
          RBBottomNavItem(icon: Icons.search, activeIcon: Icons.search, label: 'Search'),
          RBBottomNavItem(icon: Icons.bookmark, activeIcon: Icons.bookmark, label: 'Saved'),
          RBBottomNavItem(icon: Icons.settings, activeIcon: Icons.settings, label: 'Settings'),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: colors.surfaceElevated,
      selectedColor: colors.accent,
      checkmarkColor: colors.onAccent,
      labelStyle: TextStyle(
        color: selected ? colors.onAccent : colors.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _TrainSearchResult extends StatelessWidget {
  const _TrainSearchResult({required this.train, required this.onTap});

  final Train train;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RBRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(RBSpace.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                train.nameEn,
                style: RBTypography.body(context).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                train.nameBn,
                style: RBTypography.bangla(
                  context,
                  color: RBColors.of(context).onSurfaceMuted,
                  size: 14,
                ),
              ),
              const SizedBox(height: RBSpace.s),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: RBSpace.s,
                      vertical: RBSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: RBColors.of(context).primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(RBRadius.full),
                    ),
                    child: Text(
                      train.trainNo,
                      style: RBTypography.mono(context).copyWith(
                        color: RBColors.of(context).primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: RBSpace.s),
                  const Spacer(),
                  Text(
                    train.departureTime,
                    style: RBTypography.mono(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StationSearchResult extends StatelessWidget {
  const _StationSearchResult({required this.station, required this.onTap});

  final Station station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    return Card(
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RBRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(RBSpace.m),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(RBRadius.sm),
                ),
                child: const Icon(Icons.location_on, size: 24, color: Colors.blue),
              ),
              const SizedBox(width: RBSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.nameEn,
                      style: RBTypography.body(context).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      station.nameBn,
                      style: RBTypography.bangla(
                        context,
                        color: colors.onSurfaceMuted,
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                station.code,
                style: RBTypography.mono(context).copyWith(
                  color: colors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}