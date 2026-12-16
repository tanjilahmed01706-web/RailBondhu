import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../design/components.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../navigation/app_router.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';
import '../tracking/location_permission.dart';
import '../tracking/tracking_session.dart';

/// Screen 9 — Settings.
///
/// Language (Bangla/English), theme (light/dark/system), notifications,
/// location permission showing active state with immediate stop, privacy,
/// about, logout.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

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
              title: l10n.settingsBn,
              titleBn: l10n.settingsTitleBn,
              actions: [
                IconButton(icon: const Icon(Icons.search), onPressed: () {}),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(RBSpace.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile/account section.
                    _SectionTitle(context, l10n.accountInformationBn),
                    const SizedBox(height: RBSpace.m),
                    Card(
                      elevation: 0,
                      child: ListTile(
                        leading: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: colors.surfaceElevated,
                            borderRadius: BorderRadius.circular(RBRadius.md),
                          ),
                          child: const Text(
                            'R',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        title: Text(
                          'RailBondhu User',
                          style: RBTypography.body(context)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          'guest@railbondhu.app',
                          style: RBTypography.bodySmall(context),
                        ),
                        trailing: Chip(
                          label: Text(l10n.demoDataBn),
                          labelStyle: TextStyle(
                            color: colors.success,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          backgroundColor: colors.success.withValues(
                            alpha: 0.1,
                          ),
                          side: BorderSide(color: colors.success),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                        onTap: () => ref
                            .read(navProvider.notifier)
                            .go(AppRoutes.profile),
                      ),
                    ),
                    const SizedBox(height: RBSpace.l),
                    // Appearance section.
                    _SectionTitle(context, l10n.appearanceBn),
                    const SizedBox(height: RBSpace.m),
                    _SettingsCard(
                      title: l10n.languageBn,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.languageBn),
                          const SizedBox(width: RBSpace.s),
                          const Icon(Icons.language, size: 20),
                        ],
                      ),
                      onTap: () {
                        // Show language selector dialog.
                      },
                    ),
                    const SizedBox(height: RBSpace.s),
                    _SettingsCard(
                      title: l10n.themeBn,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.systemBn),
                          const SizedBox(width: RBSpace.s),
                          const Icon(Icons.opacity, size: 20),
                        ],
                      ),
                      onTap: () {
                        // Show theme selector dialog.
                      },
                    ),
                    const SizedBox(height: RBSpace.l),
                    // Notifications section.
                    _SectionTitle(context, l10n.notificationsBn),
                    const SizedBox(height: RBSpace.m),
                    _SettingsCard(
                      title: l10n.notificationsBn,
                      trailing: Switch(
                        value: false,
                        onChanged: (v) {
                          // Toggle notifications.
                        },
                        activeColor: colors.accent,
                      ),
                      onTap: null,
                    ),
                    const SizedBox(height: RBSpace.l),
                    // Location permission — shows active state with stop control.
                    _SectionTitle(context, l10n.locationPermissionBn),
                    const SizedBox(height: RBSpace.m),
                    _LocationPermissionCard(),
                    const SizedBox(height: RBSpace.l),
                    // Privacy and Security section.
                    _SectionTitle(context, l10n.privacyBn),
                    const SizedBox(height: RBSpace.m),
                    _SettingsCard(
                      title: l10n.privacyBn,
                      trailing: const Icon(Icons.keyboard_arrow_right),
                      onTap: () {},
                    ),
                    _SettingsCard(
                      title: l10n.accountSecurityBn,
                      trailing: const Icon(Icons.keyboard_arrow_right),
                      onTap: () {},
                    ),
                    _SettingsCard(
                      title: l10n.deleteAccountBn,
                      trailing: const Icon(Icons.keyboard_arrow_right),
                      onTap: () {
                        _showDeleteDialog(context);
                      },
                    ),
                    const SizedBox(height: RBSpace.l),
                    // Help & Support section.
                    _SectionTitle(context, l10n.helpBn),
                    const SizedBox(height: RBSpace.m),
                    _SettingsCard(
                      title: l10n.helpBn,
                      trailing: const Icon(Icons.keyboard_arrow_right),
                      onTap: () {},
                    ),
                    _SettingsCard(
                      title: l10n.aboutAppBn,
                      trailing: const Icon(Icons.keyboard_arrow_right),
                      onTap: () {},
                    ),
                    const SizedBox(height: RBSpace.l),
                    // Demo data label.
                    Center(
                      child: Text(
                        'RailBondhu v1.0.0 · ${l10n.demoDataBn}',
                        style: RBTypography.caption(context)
                            .copyWith(color: colors.onSurfaceDim, fontSize: 11),
                      ),
                    ),
                    const SizedBox(height: RBSpace.l),
                    // Logout.
                    SizedBox(
                      width: double.infinity,
                      height: kRBTouchTarget,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Confirm then logout.
                          _showLogoutDialog(context, ref);
                        },
                        icon: const Icon(Icons.logout),
                        label: Text(l10n.logoutBn),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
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
        currentIndex: 3,
        onTap: _onNavTap,
        items: [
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

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.logoutBn),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Navigate to login or splash.
              ref.read(navProvider.notifier).go(AppRoutes.loggedOut);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Account'),
        content: Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              'Delete',
              style: TextStyle(color: RBColors.of(context).error),
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings screen navigation tap handler.
/// Settings tab (index 3) is already active; tapping it does nothing.
void _onNavTap(int index) {
  // Settings tab is already active; no navigation needed.
}

Widget _SectionTitle(BuildContext context, String text) {
  return Text(
    text,
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  final String title;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        title: Text(title, style: RBTypography.body(context)),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}

/// Location permission card wired into the tracking feature.
///
/// Shows the active sharing state when a session is live (with an immediate
/// stop control), otherwise the permission state with a grant request.
class _LocationPermissionCard extends ConsumerWidget {
  const _LocationPermissionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(trackingSessionNotifierProvider);
    final permission = ref.watch(locationPermissionNotifierProvider);

    // Active sharing state takes precedence.
    if (session.isActive) {
      return Card(
        elevation: 0,
        child: ListTile(
          leading: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: colors.success,
              shape: BoxShape.circle,
            ),
          ),
          title: Text(
            l10n.sharingActiveBn,
            style: RBTypography.body(context)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            l10n.noBackgroundLocationBn,
            style: RBTypography.bodySmall(context),
          ),
          trailing: SizedBox(
            width: double.infinity,
            height: kRBTouchTarget,
            child: FilledButton.icon(
              onPressed: () => ref
                  .read(trackingSessionNotifierProvider.notifier)
                  .stopSharing(),
              icon: const Icon(Icons.stop),
              label: Text(l10n.stopSharingBn),
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onPrimary,
              ),
            ),
          ),
        ),
      );
    }

    // Not active: show permission state.
    Widget trailing;
    String subtitle;

    switch (permission) {
      case LocationPermissionGranted():
        subtitle = l10n.locationGrantedBn;
        trailing = SizedBox(
          width: double.infinity,
          height: kRBTouchTarget,
          child: OutlinedButton.icon(
            onPressed: () {
              // Sharing is started from a train's detail screen.
              ref.read(navProvider.notifier).go(AppRoutes.home);
            },
            icon: const Icon(Icons.location_on),
            label: Text('Start from train'),
          ),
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
            label: Text('Open settings'),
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
