import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';
import '../design/theme.dart';
import '../design/tokens.dart';

/// Screen — Logged out confirmation.
///
/// Shows a confirmation that the user has signed out and offers to return
/// to home or sign in again.
class LoggedOutScreen extends ConsumerWidget {
  const LoggedOutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RBSpace.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.logout, size: 64, color: colors.onSurfaceMuted),
                const SizedBox(height: RBSpace.l),
                Text(
                  l10n.loggedOutTitleBn,
                  style: RBTypography.heading1(context).copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: RBSpace.s),
                Text(
                  l10n.loggedOutSubBn,
                  style: RBTypography.body(context)
                      .copyWith(color: colors.onSurfaceMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: RBSpace.l),
                SizedBox(
                  width: double.infinity,
                  height: kRBTouchTarget,
                  child: FilledButton(
                    onPressed: () =>
                        ref.read(navProvider.notifier).go(AppRoutes.home),
                    child: Text(l10n.backToHomeBn),
                  ),
                ),
                const SizedBox(height: RBSpace.m),
                TextButton(
                  onPressed: () =>
                      ref.read(navProvider.notifier).go(AppRoutes.login),
                  child: Text(l10n.loginBn),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
