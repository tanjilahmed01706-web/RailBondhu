import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../data/repositories.dart';
import '../data/failures.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';

/// Screen 4 — Search & filter.
///
/// Train and station discovery with segmented tabs, debounced-ready query
/// input, recent searches, and filter chips. Results come from Supabase via
/// [TrainRepository] and [StationRepository].
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  bool _showTrains = true;
  String _query = '';

  AsyncValue<List<Train>> _trains = const AsyncValue.loading();
  AsyncValue<List<Station>> _stations = const AsyncValue.loading();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final trainRepo = ref.read(trainRepositoryProvider);
    final stationRepo = ref.read(stationRepositoryProvider);

    // Load initial data (empty query returns all).
    final trainsResult = await trainRepo.searchTrains();
    final stationsResult = await stationRepo.searchStations('');

    if (!mounted) return;
    setState(() {
      _trains = switch (trainsResult) {
        Ok(value: final v) => AsyncValue.data(v),
        Err(error: final e) => AsyncValue.error(e, StackTrace.current),
      };
      _stations = switch (stationsResult) {
        Ok(value: final v) => AsyncValue.data(v),
        Err(error: final e) => AsyncValue.error(e, StackTrace.current),
      };
    });
  }

  Future<void> _search() async {
    if (_query.isEmpty) {
      await _loadData();
      return;
    }

    if (_showTrains) {
      final trainRepo = ref.read(trainRepositoryProvider);
      // Search trains by name (client-side filter since Supabase ILIKE on
      // name_en is available via the repository).
      final result = await trainRepo.searchTrains();
      if (!mounted) return;
      setState(() {
        _trains = switch (result) {
          Ok(value: final v) => AsyncValue.data(
            v
                .where(
                  (t) =>
                      t.nameEn.toLowerCase().contains(_query.toLowerCase()) ||
                      t.trainNo.toLowerCase().contains(_query.toLowerCase()),
                )
                .toList(),
          ),
          Err(error: final e) => AsyncValue.error(e, StackTrace.current),
        };
      });
    } else {
      final stationRepo = ref.read(stationRepositoryProvider);
      final result = await stationRepo.searchStations(_query);
      if (!mounted) return;
      setState(() {
        _stations = switch (result) {
          Ok(value: final v) => AsyncValue.data(v),
          Err(error: final e) => AsyncValue.error(e, StackTrace.current),
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context);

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
                      onSubmitted: (_) => _search(),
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
                      onSelectionChanged: (s) {
                        setState(() => _showTrains = s.first);
                        _search();
                      },
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Filter chips for category.
                    Wrap(
                      spacing: RBSpace.s,
                      runSpacing: RBSpace.s,
                      children: [
                        _Chip(label: l10n.allBn, selected: true, onTap: () {}),
                        _Chip(
                          label: 'Intercity',
                          selected: false,
                          onTap: () {},
                        ),
                        _Chip(label: 'Express', selected: false, onTap: () {}),
                        _Chip(label: 'Mail', selected: false, onTap: () {}),
                        _Chip(label: 'Local', selected: false, onTap: () {}),
                      ],
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Results section.
                    Text(
                      _showTrains
                          ? '${l10n.trainsBn} (${_trains.value?.length ?? 0})'
                          : '${l10n.stationsBn} (${_stations.value?.length ?? 0})',
                      style: RBTypography.heading3(context),
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Results list.
                    ..._resultWidgets,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: RBBottomNav(
        currentIndex: 1,
        onTap: (index) => ref
            .read(navProvider.notifier)
            .go(['home', 'search', 'saved', 'settings'][index]),
        items: const [
          RBBottomNavItem(
            icon: Icons.home_filled,
            activeIcon: Icons.home_filled,
            label: 'Home',
          ),
          RBBottomNavItem(
            icon: Icons.search,
            activeIcon: Icons.search,
            label: 'Search',
          ),
          RBBottomNavItem(
            icon: Icons.bookmark,
            activeIcon: Icons.bookmark,
            label: 'Saved',
          ),
          RBBottomNavItem(
            icon: Icons.settings,
            activeIcon: Icons.settings,
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  /// Computes the result widgets based on current search state.
  List<Widget> get _resultWidgets {
    if (_showTrains) {
      return switch (_trains) {
        AsyncData(:final value) => value.asMap().entries.map((e) {
          final train = e.value;
          return _TrainSearchResult(
            train: train,
            onTap: () {
              ref.read(navProvider.notifier).selectTrain(train.id);
              ref.read(navProvider.notifier).go(AppRoutes.train(train.id));
            },
          );
        }).toList(),
        AsyncError(:final error) => [_ErrorState(message: error.toString())],
        _ => [const _LoadingState()],
      };
    } else {
      return switch (_stations) {
        AsyncData(:final value) => value.asMap().entries.map((e) {
          final station = e.value;
          return _StationSearchResult(
            station: station,
            onTap: () {
              ref.read(navProvider.notifier).selectStation(station.id);
              ref.read(navProvider.notifier).go(AppRoutes.station(station.id));
            },
          );
        }).toList(),
        AsyncError(:final error) => [_ErrorState(message: error.toString())],
        _ => [const _LoadingState()],
      };
    }
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
                style: RBTypography.body(context)
                    .copyWith(fontWeight: FontWeight.w700),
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
                      color: RBColors.of(context).primary
                          .withValues(alpha: 0.1),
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
                  Text(train.departureTime, style: RBTypography.mono(context)),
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
                child: const Icon(
                  Icons.location_on,
                  size: 24,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: RBSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.nameEn,
                      style: RBTypography.body(context)
                          .copyWith(fontWeight: FontWeight.w700),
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
                style: RBTypography.mono(context)
                    .copyWith(color: colors.onSurfaceMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: colors.error, size: 48),
          const SizedBox(height: RBSpace.m),
          Text(
            l10n.serviceUnavailableBn,
            style: RBTypography.body(context)
                .copyWith(color: colors.onSurface, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: RBSpace.s),
          Text(
            message,
            style: RBTypography.caption(context)
                .copyWith(color: colors.onSurfaceMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: RBSpace.l),
          SizedBox(
            width: double.infinity,
            height: kRBTouchTarget,
            child: FilledButton(onPressed: () {}, child: Text(l10n.retryBn)),
          ),
        ],
      ),
    );
  }
}
