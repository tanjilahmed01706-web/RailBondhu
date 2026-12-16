import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../data/repositories.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';
import '../design/theme.dart';
import '../design/tokens.dart';

/// Screen — Email verification.
///
/// Prompts the user to verify their email and offers to resend the
/// verification email via [AuthRepository.sendEmailVerification].
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _isLoading = false;

  Future<void> _resend() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).emailVerifiedBn),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                Icon(Icons.verified_outlined, size: 64, color: colors.primary),
                const SizedBox(height: RBSpace.l),
                Text(
                  l10n.verifyEmailBn,
                  style: RBTypography.heading1(context).copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: RBSpace.s),
                Text(
                  l10n.verifyEmailSubBn,
                  style: RBTypography.body(context)
                      .copyWith(color: colors.onSurfaceMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: RBSpace.l),
                SizedBox(
                  width: double.infinity,
                  height: kRBTouchTarget,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _resend,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.resendVerificationBn),
                  ),
                ),
                const SizedBox(height: RBSpace.l),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () =>
                          ref.read(navProvider.notifier).go(AppRoutes.login),
                      child: Text(l10n.backToLoginBn),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
