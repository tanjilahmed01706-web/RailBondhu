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
import '../data/failures.dart';

/// Screen 3 — Home / journey dashboard.
///
/// Brand header, prominent search, journey planner (from/to/date),
/// quick actions (Find Train/Station/Live Tracking/Saved),
/// popular routes, live trains list, and demo data label.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;
    final trainRepo = ref.watch(trainRepositoryProvider);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand header.
            RBAppBar(
              leading: const SizedBox.shrink(),
              title: l10n.appTitleBn,
              titleBn: l10n.appTitleBn,
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => ref.read(navProvider.notifier).go(AppRoutes.settings),
                ),
              ],
            ),
            // Journey planner card.
            Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(RBSpace.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.planJourneyBn,
                      style: RBTypography.heading3(context),
                    ),
                    const SizedBox(height: RBSpace.s),
                    // From/To fields.
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: l10n.fromBn,
                              hintText: 'Station name or code',
                            ),
                          ),
                        ),
                        const SizedBox(width: RBSpace.s),
                        const Icon(Icons.place, size: 24),
                        const SizedBox(width: RBSpace.s),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: l10n.toBn,
                              hintText: 'Station name or code',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Date picker.
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 18),
                        const SizedBox(width: RBSpace.s),
                        Text(
                          l10n.dateBn,
                          style: RBTypography.caption(context),
                        ),
                        const SizedBox(width: RBSpace.s),
                        const Spacer(),
                        Text(
                          'Today',
                          style: RBTypography.body(context).copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: RBSpace.m),
                    // Search button.
                    SizedBox(
                      width: double.infinity,
                      height: kRBTouchTarget,
                      child: FilledButton.icon(
                        onPressed: () {
                          // TODO: Navigate to search with pre-filled criteria.
                        },
                        icon: const Icon(Icons.search),
                        label: Text(l10n.searchTrainsBn),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: RBSpace.l),
            // Quick actions.
            Text(l10n.quickActionsBn, style: RBTypography.heading3(context)),
            const SizedBox(height: RBSpace.m),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: RBSpace.m,
              mainAxisSpacing: RBSpace.m,
              childAspectRatio: 2.6,
              children: [
                _QuickAction(
                  label: l10n.trackLiveBn,
                  labelBn: l10n.trackLiveBn,
                  icon: Icons.live_tv,
                  color: colors.accent,
                  onTap: () {
                    // Demo action; would navigate to train map.
                  },
                ),
                _QuickAction(
                  label: l10n.searchTrainsBn,
                  labelBn: l10n.searchTrainsBn,
                  icon: Icons.directions_railway,
                  color: colors.primary,
                  onTap: () => ref.read(navProvider.notifier).go(AppRoutes.search),
                ),
                _QuickAction(
                  label: l10n.searchTrainsBn,
                  labelBn: l10n.searchTrainsBn,
                  icon: Icons.directions_railway,
                  color: colors.primary,
                  onTap: () => ref.read(navProvider.notifier).go(AppRoutes.search),
                ),
                _QuickAction(
                  label: l10n.stationsBn,
                  labelBn: l10n.stationsBn,
                  icon: Icons.location_on,
                  color: colors.info,
                  onTap: () {
                    // TODO: Navigate to station finder.
                  },
                ),
                _QuickAction(
                  label: l10n.savedBn,
                  labelBn: l10n.savedTrainsBn,
                  icon: Icons.bookmark,
                  color: colors.success,
                  onTap: () => ref.read(navProvider.notifier).go(AppRoutes.saved),
                ),
              ],
            ),
            const SizedBox(height: RBSpace.l),
            // Live trains.
            Text(l10n.liveTrainsBn, style: RBTypography.heading3(context)),
            const SizedBox(height: RBSpace.m),
            FutureBuilder<List<Train>>(
              future: trainRepo.searchTrains().then((r) => (r as Ok<List<Train>, Failure>).value),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData) {
                  return const SizedBox.shrink();
                }
                final trains = snapshot.data!;
                return Column(
                  children: trains.take(3).map((t) => _TrainRow(
                    train: t,
                    onTap: () {
                      ref.read(navProvider.notifier).selectTrain(t.id);
                      ref.read(navProvider.notifier).go(AppRoutes.train(t.id));
                    },
                  )).toList(),
                );
              },
            ),
            const SizedBox(height: RBSpace.xs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ref.read(navProvider.notifier).go(AppRoutes.search),
                child: Text(l10n.seeAllBn),
              ),
            ),
            // Demo data label.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: RBSpace.m),
              child: Center(
                child: Text(
                  l10n.demoDataBn,
                  style: RBTypography.caption(context).copyWith(
                    color: colors.warning,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: RBBottomNav(
        currentIndex: 0,
        onTap: (i) => ref.read(navProvider.notifier).go(['home', 'search', 'saved', 'settings'][i]),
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

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.labelBn,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String labelBn;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    return Card(
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RBRadius.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(RBRadius.md),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: RBSpace.s),
            Text(
              label,
              style: RBTypography.caption(context).copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: RBSpace.xs),
            Text(
              labelBn,
              style: RBTypography.bangla(context, size: 11, weight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrainRow extends StatelessWidget {
  const _TrainRow({required this.train, required this.onTap});

  final Train train;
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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(RBRadius.sm),
                ),
                child: const Icon(Icons.train, size: 24, color: Colors.blue),
              ),
              const SizedBox(width: RBSpace.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      train.nameEn,
                      style: RBTypography.body(context).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      train.nameBn,
                      style: RBTypography.bangla(
                        context,
                        color: colors.onSurfaceMuted,
                        size: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: RBSpace.m),
              SizedBox(
                width: 80,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: RBSpace.s,
                        vertical: RBSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(RBRadius.full),
                      ),
                      child: Text(
                        train.trainNo,
                        style: RBTypography.mono(context).copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: RBSpace.s),
                    Text(
                      train.departureTime,
                      style: RBTypography.mono(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}