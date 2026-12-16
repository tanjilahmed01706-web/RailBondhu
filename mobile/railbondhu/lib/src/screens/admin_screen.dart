import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_router.dart';
import '../navigation/nav_provider.dart';

/// Screen 10 — Admin Dashboard.
///
/// Stations / trains / live / audit tabs with read-only lists.
/// Admin audit log appears once admin actions are tracked.
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(l10n.adminBn),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.stationsBn),
            Tab(text: l10n.trainsBn),
            Tab(text: l10n.liveTrainsBn),
            Tab(text: l10n.auditBn),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _StationsTab(),
          _TrainsTab(),
          _LiveTab(),
          _AuditTab(),
        ],
      ),
      bottomNavigationBar: RBBottomNav(
        currentIndex: 3,
        onTap: (_) {},
        items: [
          RBBottomNavItem(icon: Icons.home_filled, activeIcon: Icons.home_filled, label: 'Home'),
          RBBottomNavItem(icon: Icons.search, activeIcon: Icons.search, label: 'Search'),
          RBBottomNavItem(icon: Icons.bookmark, activeIcon: Icons.bookmark, label: 'Saved'),
          RBBottomNavItem(icon: Icons.settings, activeIcon: Icons.settings, label: 'Settings'),
        ],
      ),
    );
  }
}

class _StationsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(RBSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.stationsBn} (8)',
            style: RBTypography.heading3(context),
          ),
          const SizedBox(height: RBSpace.m),
          ...List.generate(
            5,
            (i) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: RBSpace.m),
              child: ListTile(
                title: Text(
                  _stationName(i),
                  style: RBTypography.body(context).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  _stationSubtitle(i),
                  style: RBTypography.caption(context).copyWith(
                    color: colors.onSurfaceMuted,
                  ),
                ),
                trailing: Text(
                  '...${_stationId(i)}',
                  style: const TextStyle(
                    fontFamily: 'IBMPlexMono',
                    fontSize: 11,
                  ),
                ),
                onTap: () {
                  // Navigate to station screen.
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _stationName(int i) {
    return ['Dhaka', 'Chattogram', 'Rajshahi', 'Sylhet', 'Kolkata'][i];
  }

  String _stationSubtitle(int i) {
    return [
      'ঢাকা · DA · Dhaka district',
      'চট্টগ্রাম · CG · Chattogram district',
      'রাজশাহী · RJP · Rajshahi district',
      'সিলেট · SYL · Sylhet district',
      'কোলকা · CCU · Kolkata district',
    ][i];
  }

  String _stationId(int i) {
    return ['s01', 's02', 's03', 's04', 's05'][i];
  }
}

class _TrainsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(RBSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${l10n.trainsBn} (12)',
            style: RBTypography.heading3(context),
          ),
          const SizedBox(height: RBSpace.m),
          ...List.generate(
            6,
            (i) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: RBSpace.m),
              child: ListTile(
                title: Text(
                  _trainName(i),
                  style: RBTypography.body(context).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${_trainNumber(i)} · ${_trainCategory(i)} • ${_trainStatus(i)}',
                  style: RBTypography.caption(context).copyWith(
                    color: colors.onSurfaceMuted,
                  ),
                ),
                trailing: Text(
                  '...${_trainId(i)}',
                  style: const TextStyle(
                    fontFamily: 'IBMPlexMono',
                    fontSize: 11,
                  ),
                ),
                onTap: () {
                  // Navigate to train details.
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _trainName(int i) {
    return [
      'Sonar Bangla Express',
      'Meghna Express',
      'Padma Express',
      'Mohanagar Express',
      'Bara Akar Express',
      'Kamal Express',
    ][i];
  }

  String _trainNumber(int i) {
    return ['726', '709', '753', '771', '801', '823'][i];
  }

  String _trainCategory(int i) {
    return ['Intercity', 'Express', 'Express', 'Mail', 'Express', 'Local'][i];
  }

  String _trainStatus(int i) {
    return ['ontime', 'ontime', 'delayed', 'ontime', 'early', 'ontime'][i];
  }

  String _trainId(int i) {
    return ['t001', 't002', 't003', 't004', 't005', 't006'][i];
  }
}

class _LiveTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(RBSpace.m),
          child: Text(
            'লাইভ ট্রেনসমূহ',
            style: RBTypography.heading3(context),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: RBSpace.m),
            itemCount: 3,
            itemBuilder: (context, i) {
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: RBSpace.m),
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(RBRadius.sm),
                    ),
                    child: Icon(Icons.live_tv, size: 24, color: Colors.blue),
                  ),
                  title: Text(
                    'Sonar Bangla Express',
                    style: RBTypography.body(context).copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Updated 2m ago • 68 km/h',
                    style: RBTypography.caption(context).copyWith(
                      color: colors.onSurfaceMuted,
                    ),
                  ),
                  trailing: const Icon(Icons.map, size: 20),
                  onTap: () {
                    // Navigate to live map.
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AuditTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(RBSpace.m),
          child: Text(
            'অডিট লগ',
            style: RBTypography.heading3(context),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: RBSpace.m),
            itemCount: 2,
            itemBuilder: (context, i) {
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: RBSpace.m),
                child: ListTile(
                  leading: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(RBRadius.sm),
                    ),
                    child: const Icon(Icons.admin_panel_settings, size: 18),
                  ),
                  title: Text(
                    i == 0 ? 'Train status updated' : 'Station name edited',
                    style: RBTypography.body(context),
                  ),
                  subtitle: Text(
                    i == 0
                        ? 'Sonar Bangla Express: delayed by 15m'
                        : 'Dhaka (DHKA) → ঢাকা',
                    style: RBTypography.caption(context).copyWith(
                      color: colors.onSurfaceMuted,
                    ),
                  ),
                  trailing: Text(
                    '2 min ago',
                    style: RBTypography.caption(context).copyWith(
                      color: colors.onSurfaceDim,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}