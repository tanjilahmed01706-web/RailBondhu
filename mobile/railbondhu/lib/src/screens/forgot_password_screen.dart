import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../data/failures.dart';
import '../data/repositories.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';
import '../design/theme.dart';
import '../design/tokens.dart';

/// Screen — Forgot password: send a password reset email.
///
/// Wired to [AuthRepository.resetPassword]. On success shows a confirmation
/// message and offers to return to login.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final repo = ref.read(authRepositoryProvider);
    final result = await repo.resetPassword(_emailController.text.trim());

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.when(
      onOk: (_) => setState(() => _emailSent = true),
      onErr: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = RBColors.of(context);
    final l10n = AppLocalizations.of(context);

    if (_emailSent) {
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
                  Icon(
                    Icons.mark_email_read_outlined,
                    size: 64,
                    color: colors.success,
                  ),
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
                      onPressed: () =>
                          ref.read(navProvider.notifier).go(AppRoutes.login),
                      child: Text(l10n.backToLoginBn),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RBSpace.l),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.forgotPasswordBn,
                    style: RBTypography.heading1(context).copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: RBSpace.s),
                  Text(
                    l10n.sendResetLinkBn,
                    style: RBTypography.body(context)
                        .copyWith(color: colors.onSurfaceMuted),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: RBSpace.l),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _sendReset(),
                    decoration: InputDecoration(
                      labelText: l10n.emailAddressBn,
                      hintText: l10n.emailBn,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return l10n.emailRequiredBn;
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(value)) {
                        return l10n.invalidEmailBn;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: RBSpace.l),
                  SizedBox(
                    width: double.infinity,
                    height: kRBTouchTarget,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _sendReset,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.sendResetLinkBn),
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
      ),
    );
  }
}
