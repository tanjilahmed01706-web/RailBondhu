import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../data/repositories.dart';
import '../data/failures.dart';
import '../navigation/screen_constants.dart';
import '../navigation/nav_provider.dart';
import '../design/theme.dart';
import '../design/tokens.dart';

/// Screen — Login with email + password.
///
/// Wired to [AuthRepository.signInWithPassword]. On success the auth notifier
/// is set to signed in and the router redirects to home. On failure a snackbar
/// shows the failure code.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final repo = ref.read(authRepositoryProvider);
    final result = await repo.signInWithPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.when(
      onOk: (_) {
        ref.read(navProvider.notifier).go(AppRoutes.home);
      },
      onErr: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              failure.code == 'auth_error'
                  ? AppLocalizations.of(context).invalidCredentialsBn
                  : failure.message,
            ),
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
                    l10n.welcomeBackBn,
                    style: RBTypography.heading1(context).copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: RBSpace.s),
                  Text(
                    l10n.signInSubtitleBn,
                    style: RBTypography.body(context)
                        .copyWith(color: colors.onSurfaceMuted),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: RBSpace.l),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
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
                  const SizedBox(height: RBSpace.m),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _signIn(),
                    decoration: InputDecoration(
                      labelText: l10n.passwordBn,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return l10n.passwordRequiredBn;
                      }
                      if (value.length < 6) {
                        return l10n.passwordTooShortBn;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: RBSpace.m),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => ref
                          .read(navProvider.notifier)
                          .go(AppRoutes.forgotPassword),
                      child: Text(l10n.forgotPasswordBn),
                    ),
                  ),
                  const SizedBox(height: RBSpace.l),
                  SizedBox(
                    width: double.infinity,
                    height: kRBTouchTarget,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _signIn,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.signInButtonBn),
                    ),
                  ),
                  const SizedBox(height: RBSpace.l),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: RBSpace.s,
                        ),
                        child: Text(
                          l10n.orContinueWithBn,
                          style: RBTypography.caption(context)
                              .copyWith(color: colors.onSurfaceMuted),
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: RBSpace.l),
                  SizedBox(
                    width: double.infinity,
                    height: kRBTouchTarget,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.login),
                      label: Text(l10n.continueGoogleBn),
                    ),
                  ),
                  const SizedBox(height: RBSpace.l),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(l10n.noAccountBn),
                      const SizedBox(width: RBSpace.s),
                      TextButton(
                        onPressed: () => ref
                            .read(navProvider.notifier)
                            .go(AppRoutes.register),
                        child: Text(l10n.signupBn),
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
