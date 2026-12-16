import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../data/models.dart';
import '../navigation/app_router.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';

/// Screen 8 — Saved Journeys / Saved Trains.
///
/// Saved trains + recent searches tabs, remove/manage, alerts toggle,
/// empty state when no saved journeys.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RBAppBar(
              leading: const SizedBox.shrink(),
              title: l10n.savedJourneysBn,
              titleBn: l10n.savedJourneysBn,
              actions: [
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    ref.read(navProvider.notifier).go(AppRoutes.search);
                  },
                ),
              ],
            ),
            // Tab selector.
            Padding(
              padding: EdgeInsets.all(16),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'trains', label: Text('Saved Trains')),
                  ButtonSegment(value: 'recent', label: Text('Recent Searches')),
                ],
                selected: {'trains'},
                onSelectionChanged: (_) {},
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(RBSpace.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Saved trains section.
                    Text(
                      l10n.savedTrainsBn,
                      style: RBTypography.heading3(context),
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Saved trains list (demo data).
                    ...List.generate(
                      3,
                      (i) => _SavedTrainCard(
                        train: _demoTrain(i),
                        onTap: () {
                          // Navigate to train details.
                        },
                        onToggleAlert: (enabled) {
                          // Toggle alert.
                        },
                        onRemove: () {
                          // Remove from saved.
                        },
                      ),
                    ),
                    const SizedBox(height: RBSpace.l),
                    // Clear all button.
                    SizedBox(
                      width: double.infinity,
                      height: kRBTouchTarget,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Clear all saved.
                        },
                        icon: const Icon(Icons.delete_forever),
                        label: Text(l10n.clearAllBn),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
                        ),
                      ),
                    ),
                    const SizedBox(height: RBSpace.l),
                    // Demo data label.
                    Center(
                      child: Text(
                        l10n.demoDataBn,
                        style: RBTypography.caption(context).copyWith(
                          color: colors.warning,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const RBBottomNav(
        currentIndex: 2,
        onTap: null,
        items: const [
          RBBottomNavItem(icon: Icons.home_filled, activeIcon: Icons.home_filled, label: 'Home'),
          RBBottomNavItem(icon: Icons.search, activeIcon: Icons.search, label: 'Search'),
          RBBottomNavItem(icon: Icons.bookmark, activeIcon: Icons.bookmark, label: 'Saved'),
          RBBottomNavItem(icon: Icons.settings, activeIcon: Icons.settings, label: 'Settings'),
        ],
      ),
    );
  }

  Train _demoTrain(int i) {
    return Train(
      id: 'saved_t${i + 1}',
      trainNo: ['726', '709', '753'][i],
      nameEn: ['Sonar Bangla Express', 'Meghna Express', 'Padma Express'][i],
      nameBn: ['সোনার বাংলা এক্সপ্রেস', 'মেঘনা এক্সপ্রেস', 'পদ্মা এক্সপ্রেস'][i],
      category: 'Intercity',
      fromStationId: 'dhaka',
      toStationId: 'chittagong',
      departureTime: ['07:00', '08:30', '06:15'][i],
      arrivalTime: ['12:30', '15:45', '10:45'][i],
      duration: ['5h 30m', '7h 15m', '4h 30m'][i],
      status: 'ontime',
    );
  }
}

class _SavedTrainCard extends StatelessWidget {
  const _SavedTrainCard({
    required this.train,
    required this.onTap,
    required this.onToggleAlert,
    required this.onRemove,
  });

  final Train train;
  final VoidCallback onTap;
  final void Function(bool) onToggleAlert;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: RBSpace.m),
      child: Column(
        children: [
          ListTile(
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
              'ঢাকা → চট্টগ্রাম · #${train.trainNo}',
              style: RBTypography.caption(context).copyWith(
                color: colors.onSurfaceMuted,
              ),
            ),
            trailing: RBStatusChip(status: TrainStatus.onTime),
            onTap: onTap,
          ),
          // Actions row.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: RBSpace.m, vertical: RBSpace.s),
            child: Row(
              children: [
                // Alerts toggle.
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.notifications, size: 18),
                      const SizedBox(width: RBSpace.s),
                      Text(
                        l10n.trackAlertsBn,
                        style: RBTypography.bodySmall(context),
                      ),
                      const Spacer(),
                      Switch(
                        value: true,
                        onChanged: onToggleAlert,
                        activeColor: colors.accent,
                      ),
                    ],
                  ),
                ),
                // Remove button.
                TextButton.icon(
                  onPressed: onRemove,
                  icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red),
                  label: Text(
                    l10n.removeSavedBn,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Recent searches tab content.
class _RecentSearchesTab extends StatelessWidget {
  const _RecentSearchesTab();

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: RBSpace.m),
        Text(
          'Recent Searches',
          style: RBTypography.heading3(context),
        ),
        const SizedBox(height: RBSpace.m),
        // Recent search history (demo data).
        ...List.generate(
          3,
          (i) => Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: RBSpace.m),
            child: ListTile(
              leading: const Icon(Icons.history, size: 20),
              title: const Text('Dhaka to Chattogram'),
              subtitle: const Text('Yesterday, 08:15 AM'),
              trailing: const Icon(Icons.search),
              onTap: () {},
            ),
          ),
        ),
        const SizedBox(height: RBSpace.l),
        Center(
          child: TextButton(
            onPressed: () {},
            child: Text(l10n.clearBn),
          ),
        ),
      ],
    );
  }
}